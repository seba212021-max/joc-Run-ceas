"""Probă Blender fără interfață: o ciupercă low-poly cu vertex colors, două niveluri de detaliu, export USD și o randare.
Utilizare: python unelte/model_proba.py <folder>"""
import math, pathlib, sys
import bpy

out = pathlib.Path(sys.argv[1]).resolve()
out.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scena = bpy.context.scene


def picteaza(ob, culoare):
    """Culoare + umbră coaptă simplu, după orientarea fiecărei fețe."""
    strat = ob.data.color_attributes.new("displayColor", "FLOAT_COLOR", "CORNER")
    for fata in ob.data.polygons:
        k = 0.55 + 0.45 * max(0.0, fata.normal.z)
        for i in fata.loop_indices:
            strat.data[i].color = (*[c * k for c in culoare], 1)


bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=0.35, depth=1.0, location=(0, 0, 0.5))
picior = bpy.context.object
picteaza(picior, (0.95, 0.85, 0.65))
bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=1, location=(0, 0, 1))
palarie = bpy.context.object
palarie.scale = (1, 1, 0.65)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
picteaza(palarie, (0.95, 0.18, 0.12))
picior.select_set(True)
bpy.ops.object.join()
lod0 = bpy.context.object
lod0.name = "Ciuperca_LOD0"

mat = bpy.data.materials.new("Culori")
mat.use_nodes = True
nod = mat.node_tree.nodes.new("ShaderNodeVertexColor")
nod.layer_name = "displayColor"
mat.node_tree.links.new(nod.outputs["Color"], mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
lod0.data.materials.clear()
lod0.data.materials.append(mat)

lod1 = lod0.copy()
lod1.data = lod0.data.copy()
lod1.name = "Ciuperca_LOD1"
scena.collection.objects.link(lod1)
bpy.context.view_layer.objects.active = lod1
mod = lod1.modifiers.new("redu", "DECIMATE")
mod.ratio = 0.25
bpy.ops.object.modifier_apply(modifier="redu")
lod1.location.x = 2.4


def triunghiuri(ob):
    ob.data.calc_loop_triangles()
    return len(ob.data.loop_triangles)


t0, t1 = triunghiuri(lod0), triunghiuri(lod1)
print(f"LOD0: {t0} triunghiuri, LOD1: {t1} triunghiuri")
assert 0 < t1 < t0 * 0.4
bpy.ops.wm.usd_export(filepath=str(out / "ciuperca.usdc"), export_materials=False, triangulate_meshes=True)

cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
cam.location, cam.rotation_euler = (1.2, -7, 2.6), (math.radians(76), 0, 0)
soare = bpy.data.objects.new("Soare", bpy.data.lights.new("Soare", "SUN"))
soare.data.energy, soare.rotation_euler = 3, (math.radians(40), 0, math.radians(30))
for ob in (cam, soare):
    scena.collection.objects.link(ob)
scena.camera = cam
scena.world = bpy.data.worlds.new("Cer")
scena.world.color = (0.35, 0.6, 0.9)
r = scena.render
r.engine, r.resolution_x, r.resolution_y, r.filepath = "CYCLES", 640, 400, str(out / "ciuperca.png")
scena.cycles.device, scena.cycles.samples = "CPU", 16
bpy.ops.render.render(write_still=True)
