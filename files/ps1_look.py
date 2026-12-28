# PS1 look for the whole scene. Scripting tab > New > paste > Run. Tested in Blender 4.5 LTS and 5.2 LTS (EEVEE).
# Free to use in any project, no credit needed. Save your file first: it edits every material that has a texture.
import bpy

W, H = 320, 240          # render size, also the grid the vertices snap to
SNAP, AFFINE, DITHER = True, True, True

if bpy.app.version < (4, 5, 0):
    raise RuntimeError("This script needs Blender 4.5 or newer")
NEW = bpy.app.version >= (5, 0, 0)                  # Blender 5 changed the compositor
if bpy.context.scene.camera is None:
    raise RuntimeError("Add a camera first: the vertices snap to its pixels")

scene = bpy.context.scene
r = scene.render
r.engine = "BLENDER_EEVEE" if NEW else "BLENDER_EEVEE_NEXT"
r.resolution_x, r.resolution_y, r.resolution_percentage = W, H, 100
r.filter_size = 0                                   # no anti-aliasing
scene.view_settings.view_transform = "Standard"     # AgX and Filmic would wash out the colours


def link(tree, a, b):
    tree.links.new(a, b)


def math(tree, kind, op, a, b=None):
    n = tree.nodes.new(kind)
    n.operation = op
    for sock, v in zip(n.inputs, (a, b)):
        if isinstance(v, (int, float)):
            sock.default_value = v
        elif v is not None:
            link(tree, v, sock)
    return n.outputs[0]


def geometry_group():
    """Moves each vertex to a whole pixel, and stores uv * depth for the affine warp."""
    g = bpy.data.node_groups.new("PS1 look", "GeometryNodeTree")
    for name, way in (("Geometry", "INPUT"), ("Geometry", "OUTPUT")):
        g.interface.new_socket(name, in_out=way, socket_type="NodeSocketGeometry")
    g.interface.new_socket("UV map", in_out="INPUT", socket_type="NodeSocketString")
    new = g.nodes.new
    gin, gout = new("NodeGroupInput"), new("NodeGroupOutput")
    cam, info = new("GeometryNodeInputActiveCamera"), new("GeometryNodeObjectInfo")
    info.transform_space = "RELATIVE"
    link(g, cam.outputs[0], info.inputs["Object"])
    view = new("FunctionNodeInvertMatrix")
    link(g, info.outputs["Transform"], view.inputs[0])
    lens = new("GeometryNodeCameraInfo")
    link(g, cam.outputs[0], lens.inputs[0])
    clip = new("FunctionNodeMatrixMultiply")                    # object space to screen space
    link(g, lens.outputs["Projection Matrix"], clip.inputs[0])
    link(g, view.outputs[0], clip.inputs[1])
    back = new("FunctionNodeInvertMatrix")
    link(g, clip.outputs[0], back.inputs[0])

    pos = new("GeometryNodeInputPosition").outputs[0]
    geo = gin.outputs["Geometry"]
    if SNAP:
        screen = new("FunctionNodeProjectPoint")
        link(g, pos, screen.inputs[0])
        link(g, clip.outputs[0], screen.inputs[1])
        snap = new("ShaderNodeVectorMath")
        snap.operation = "SNAP"
        link(g, screen.outputs[0], snap.inputs[0])
        snap.inputs[1].default_value = (2 / W, 2 / H, 1e-7)     # the screen goes from -1 to 1
        world = new("FunctionNodeProjectPoint")
        link(g, snap.outputs[0], world.inputs[0])
        link(g, back.outputs[0], world.inputs[1])
        move = new("GeometryNodeSetPosition")
        link(g, geo, move.inputs["Geometry"])
        link(g, world.outputs[0], move.inputs["Position"])
        geo = move.outputs[0]
    if AFFINE:
        local = new("FunctionNodeTransformPoint")
        link(g, pos, local.inputs[0])
        link(g, view.outputs[0], local.inputs[1])
        xyz = new("ShaderNodeSeparateXYZ")
        link(g, local.outputs[0], xyz.inputs[0])
        depth = math(g, "ShaderNodeMath", "MAXIMUM", math(g, "ShaderNodeMath", "MULTIPLY", xyz.outputs[2], -1), 0.01)
        uv = new("GeometryNodeInputNamedAttribute")
        uv.data_type = "FLOAT_VECTOR"
        link(g, gin.outputs["UV map"], uv.inputs["Name"])
        part = new("ShaderNodeSeparateXYZ")
        link(g, uv.outputs[0], part.inputs[0])
        join = new("ShaderNodeCombineXYZ")
        link(g, math(g, "ShaderNodeMath", "MULTIPLY", part.outputs[0], depth), join.inputs[0])
        link(g, math(g, "ShaderNodeMath", "MULTIPLY", part.outputs[1], depth), join.inputs[1])
        link(g, depth, join.inputs[2])
        store = new("GeometryNodeStoreNamedAttribute")
        store.data_type, store.domain = "FLOAT_VECTOR", "CORNER"
        store.inputs["Name"].default_value = "ps1_uvw"
        link(g, geo, store.inputs["Geometry"])
        link(g, join.outputs[0], store.inputs["Value"])
        geo = store.outputs[0]
    link(g, geo, gout.inputs[0])
    return g


def fix_material(mat):
    """No filtering, and in the affine mode uv * depth / depth, which removes the perspective correction."""
    t = mat.node_tree
    for tex in [n for n in t.nodes if n.type == "TEX_IMAGE"]:
        tex.interpolation = "Closest"
        if AFFINE and not tex.inputs["Vector"].is_linked:
            at = t.nodes.new("ShaderNodeAttribute")
            at.attribute_name = "ps1_uvw"
            s, c = t.nodes.new("ShaderNodeSeparateXYZ"), t.nodes.new("ShaderNodeCombineXYZ")
            link(t, at.outputs["Vector"], s.inputs[0])
            for k in (0, 1):
                link(t, math(t, "ShaderNodeMath", "DIVIDE", s.outputs[k], s.outputs[2]), c.inputs[k])
            link(t, c.outputs[0], tex.inputs["Vector"])


def dither():
    """15-bit colour with the console's 4x4 table, in the compositor."""
    table = ((-4, 0, -3, 1), (2, -2, 3, -1), (-3, 1, -4, 0), (3, -1, 2, -2))
    img = bpy.data.images.new("PS1 dither", W, H, float_buffer=True, is_data=True)
    img.pixels = [c for y in range(H) for x in range(W) for c in (*(table[(H - 1 - y) % 4][x % 4],) * 3, 1)]
    img.pack()
    if NEW:
        t = bpy.data.node_groups.new("PS1 dither", "CompositorNodeTree")
        t.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
        if hasattr(scene, "compositing_node_group"):
            scene.compositing_node_group = t
        else:                                                   # 5.3 has a stack of effects
            scene.compositor_effects.clear()
            scene.compositor_effects.new("PS1 dither").node_group = t
    else:
        scene.use_nodes = True
        t = scene.node_tree
        t.nodes.clear()
    new, m = t.nodes.new, "ShaderNodeMath" if NEW else "CompositorNodeMath"
    layer, pattern = new("CompositorNodeRLayers"), new("CompositorNodeImage")
    out = new("NodeGroupOutput" if NEW else "CompositorNodeComposite")
    pattern.image = img
    to, back = new("CompositorNodeConvertColorSpace"), new("CompositorNodeConvertColorSpace")
    to.from_color_space, to.to_color_space = "Linear Rec.709", "sRGB"
    back.from_color_space, back.to_color_space = "sRGB", "Linear Rec.709"
    split, d, join = new("CompositorNodeSeparateColor"), new("CompositorNodeSeparateColor"), new("CompositorNodeCombineColor")
    link(t, layer.outputs["Image"], to.inputs[0])
    link(t, to.outputs[0], split.inputs[0])
    link(t, pattern.outputs["Image"], d.inputs[0])
    for k in range(3):
        v = math(t, m, "MULTIPLY", split.outputs[k], 255)
        v = math(t, m, "FLOOR", math(t, m, "DIVIDE", math(t, m, "ADD", v, d.outputs[0]), 8))
        v = math(t, m, "DIVIDE", math(t, m, "MINIMUM", math(t, m, "MAXIMUM", v, 0), 31), 31)
        link(t, v, join.inputs[k])
    link(t, join.outputs[0], back.inputs[0])
    link(t, back.outputs[0], out.inputs[0])


group = geometry_group()
for ob in scene.objects:
    if ob.type == "MESH":
        if ob.data.uv_layers and "PS1 look" not in ob.modifiers:
            mod = ob.modifiers.new("PS1 look", "NODES")
            mod.node_group = group
            key = next(s.identifier for s in group.interface.items_tree if s.name == "UV map")
            if bpy.app.version >= (5, 2, 0):
                getattr(mod.properties.inputs, key).value = ob.data.uv_layers.active.name
            else:
                mod[key] = ob.data.uv_layers.active.name
for mat in bpy.data.materials:
    if mat.use_nodes:
        fix_material(mat)
if DITHER:
    dither()
