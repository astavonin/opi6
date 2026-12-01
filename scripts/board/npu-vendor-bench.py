#!/usr/bin/env python3
"""Vendor NOE latency on the NPU, timed two ways so the numbers are comparable elsewhere.

Runs ON THE BOARD, and only while the stock 5.11.0 driver is loaded — libnoe fails its
first QUERY_CAP against the zv3 driver. Select the driver with `npu-driver.sh stock`.

    . ~/zhouyi/venv/bin/activate
    PYTHONPATH=/usr/local/lib/python3.12/dist-packages python3 npu-vendor-bench.py

`EngineInfer.forward()` is not an inference call. Per invocation it creates a job,
quantizes every input through float64 in numpy, loads the tensors, runs
`noe_job_infer_sync`, reads every output back and rescales it to float32, then cleans the
job. Timing the whole call therefore charges host work to the NPU — for supercombo that
is 2.36 M input elements quantized and 1.97 M rescaled. The wrapper records the inner
`infer_sync` time itself, so one run yields both figures and the difference between them.
"""
import sys
import time

import numpy as np
from NOE_Engine import EngineInfer

MODELS = "/home/astavonin/zhouyi/models"

# Shapes carry the leading batch axis `add_batch_axis.py` declares; see docs/npu-openpilot.md.
SUPERCOMBO_SHAPES = [
    ("new_img", (1, 2, 6, 128, 256), np.uint8),
    ("desire", (1, 8), np.float16),
    ("traffic_convention", (1, 1, 2), np.float16),
    ("action_t", (1, 1, 2), np.float16),
    ("state_img_q", (1, 2, 5, 6, 128, 256), np.uint8),
    ("state_desire_q", (1, 132, 1, 8), np.float16),
    ("state_feat_q", (1, 128, 1, 512), np.float16),
]


def make_supercombo_inputs():
    rng = np.random.default_rng(0)
    return [
        rng.integers(0, 256, size=s, dtype=np.uint8)
        if d == np.uint8
        else rng.standard_normal(s).astype(d)
        for _, s, d in SUPERCOMBO_SHAPES
    ]


def make_mobilenet_inputs():
    rng = np.random.default_rng(0)
    return [rng.random((1, 3, 224, 224), dtype=np.float32)]


def bench(name, path, inputs, iters):
    m = EngineInfer(path)
    out = m.forward(inputs)  # warm-up, discarded
    print(f"\n### {name}")
    print("outputs:", [np.asarray(o).shape for o in out])

    wall, dev = [], []
    for _ in range(iters):
        t0 = time.perf_counter()
        m.forward(inputs)
        wall.append((time.perf_counter() - t0) * 1000)
        dev.append(m.get_cur_dur() * 1000)
    m.clean()

    wall, dev = np.array(wall), np.array(dev)
    host = wall - dev
    print(f"iters {iters}, warm (first call discarded)")
    for label, a in (
        ("forward() wall", wall),
        ("noe_job_infer_sync", dev),
        ("host overhead", host),
    ):
        print(
            f"  {label:<20} mean {a.mean():7.2f}  min {a.min():7.2f}  "
            f"max {a.max():7.2f}  p50 {np.percentile(a, 50):7.2f} ms"
        )
    print(f"  device-time rate     {1000 / dev.mean():.1f}/s")


CASES = {
    "mobilenet": ("mobilenet_v2 (hub 25Q3 prebuilt)", f"{MODELS}/mobilenet_v2.cix",
                  make_mobilenet_inputs, 30),
    "supercombo": ("supercombo (our 25Q3 build)", f"{MODELS}/supercombo_packed.cix",
                   make_supercombo_inputs, 20),
}

wanted = sys.argv[1:] or list(CASES)
print("=== vendor NOE path, two timers ===")
for key in wanted:
    if key not in CASES:
        sys.exit(f"unknown case {key!r}; choose from {', '.join(CASES)}")
    label, path, make_inputs, iters = CASES[key]
    bench(label, path, make_inputs(), iters)
