# Writes tools/studio/import_style_<style>.luau from the sizes Blender saved.
# Use: python3 tools/studio/make_style_import.py <style> <asset id>
import json
import os
import sys

style, asset = sys.argv[1], sys.argv[2]
data = json.load(open(os.path.expanduser("~/Desktop/HABLOX-assets/styles/style_%s.json" % style)))


def num(v):
    return ("%.3f" % v).rstrip("0").rstrip(".")


table = "{" + ",".join("%s={%s}" % (k, ",".join(num(v) for v in d)) for k, d in data.items()) + "}"
here = os.path.dirname(os.path.abspath(__file__))
body = open(os.path.join(here, "import_style_modern.luau")).read()
start = body.index("local ReplicatedStorage")
head = (
    "-- Puts the Blender parts of the %s furniture style into\n"
    "-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they\n"
    "-- ever go missing. The parts come from tools/blender/style_sets.py.\n" % style
)
out = head + "local ASSET_ID = %s\nlocal DATA = %s\n" % (asset, table) + body[start:].replace("modern parts", style + " parts")
open(os.path.join(here, "import_style_%s.luau" % style), "w").write(out)
print(len(data), "parts")
