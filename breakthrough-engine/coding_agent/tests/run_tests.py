import inspect, sys, tempfile, traceback
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import test_harness as t
passed = failed = 0
for name, fn in sorted(vars(t).items()):
    if not name.startswith("test_"):
        continue
    try:
        if "tmp_path" in inspect.signature(fn).parameters:
            with tempfile.TemporaryDirectory() as d:
                fn(Path(d))
        else:
            fn()
        passed += 1; print("PASS", name)
    except Exception:
        failed += 1; print("FAIL", name); traceback.print_exc()
print(f"{passed} passed, {failed} failed")
sys.exit(1 if failed else 0)
