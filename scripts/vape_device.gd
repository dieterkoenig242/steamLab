@tool
extends Node3D
class_name VapeDevice
## Blank pod-style vape device — fully procedural, completely unbranded.
##
## The whole shell is neutral matte "clay" so ANY design can be applied later:
##   * paint the front-face albedo (its UVs fill the 0..1 space = the design area)
##   * drop a Godot Decal over the front face
##   * or just assign your own StandardMaterial3D / ShaderMaterial to `Shell`.
##
## Form matches the reference: a flat chamfered slab, a stepped narrower
## mouthpiece with an oval vapor slot, a slim tinted side window and a tiny
## front pinhole indicator. Nothing here carries text, colour or branding.

@export_group("Body")
@export var body_size := Vector3(4.2, 8.5, 1.7)
@export var body_corner := 0.6
@export var body_bevel := 0.22

@export_group("Mouthpiece")
@export var mouth_size := Vector3(1.8, 1.2, 1.4)
@export var mouth_corner := 0.35
@export var mouth_bevel := 0.18
@export var mouth_inset := 0.15 ## how far the mouthpiece sinks into the body

@export_group("Details")
@export var show_window := true
@export var show_pinhole := true
@export var show_vapor_slot := true

@export_group("Tools")
@export var rebuild := false:
	set(v):
		if v:
			_build()

# Neutral template colours — deliberately blank.
const CLAY := Color(0.541, 0.553, 0.565) # primer / clay gray
const TINT := Color(0.10, 0.11, 0.13)    # smoked window insert
const DARK := Color(0.05, 0.055, 0.06)   # pinhole / vapor slot

const CORNER_SEG := 5 # segments per rounded corner

func _ready() -> void:
	_build()

# ---------------------------------------------------------------------------
#  Build
# ---------------------------------------------------------------------------
func _build() -> void:
	for c in get_children():
		c.queue_free()

	# --- Shell (body + mouthpiece as one watertight surface) ---------------
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_prism(st, Vector3.ZERO, body_size, body_corner, body_bevel, true)
	var mouth_y := body_size.y * 0.5 + mouth_size.y * 0.5 - mouth_inset
	_add_prism(st, Vector3(0, mouth_y, 0), mouth_size, mouth_corner, mouth_bevel, false)
	st.generate_normals()
	st.generate_tangents()

	var shell := MeshInstance3D.new()
	shell.name = "Shell"
	shell.mesh = st.commit()
	shell.material_override = _clay_material()
	add_child(shell)

	var hz := body_size.z * 0.5
	var hy := body_size.y * 0.5
	var hx := body_size.x * 0.5

	# --- Tinted side window (proud pane on the +X face) -------------------
	if show_window:
		var win := MeshInstance3D.new()
		win.name = "Window"
		win.mesh = _flat_rrect(0.28, 0.85, 0.2)
		win.material_override = _tint_material()
		win.rotation = Vector3(0, -PI * 0.5, 0)      # face +X
		win.position = Vector3(hx + 0.006, hy - 1.55, 0)
		add_child(win)

	# --- Front pinhole indicator (dot on the +Z design face) --------------
	if show_pinhole:
		var pin := MeshInstance3D.new()
		pin.name = "Pinhole"
		pin.mesh = _disc(0.09, 12)
		pin.material_override = _dark_material()
		pin.position = Vector3(0, -hy + 1.4, hz + 0.006) # face +Z
		add_child(pin)

	# --- Oval vapor slot (dark ellipse on the mouthpiece top) -------------
	if show_vapor_slot:
		var slot := MeshInstance3D.new()
		slot.name = "VaporSlot"
		slot.mesh = _disc(1.0, 20)
		slot.material_override = _dark_material()
		slot.scale = Vector3(0.42, 0.15, 1.0)            # squash to an oval
		slot.rotation = Vector3(-PI * 0.5, 0, 0)         # lay flat, face +Y
		var mouth_top := mouth_y + mouth_size.y * 0.5
		slot.position = Vector3(0, mouth_top + 0.006, 0)
		add_child(slot)

# ---------------------------------------------------------------------------
#  Prism (chamfered rounded slab)
# ---------------------------------------------------------------------------
func _add_prism(st: SurfaceTool, center: Vector3, size: Vector3, corner: float,
		bevel: float, design_uv: bool) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var ro := clampf(corner, 0.0, minf(hx, hy))
	var bv := clampf(bevel, 0.0, minf(hz, minf(hx, hy) - 0.02))
	var ri := maxf(ro - bv, 0.02)

	var outer := _rrect(hx, hy, ro)                 # full silhouette
	var inner := _rrect(hx - bv, hy - bv, ri)       # inset cap ring

	var zf := hz
	var zfw := hz - bv
	var zbw := -hz + bv
	var zb := -hz

	_add_cap(st, center, inner, zf, hx, hy, design_uv)   # front design face
	_add_strip(st, center, inner, zf, outer, zfw)        # front bevel
	_add_strip(st, center, outer, zfw, outer, zbw)       # side wall
	_add_strip(st, center, outer, zbw, inner, zb)        # back bevel
	_add_cap(st, center, inner, zb, hx, hy, false)       # back face

func _rrect(hx: float, hy: float, r: float) -> PackedVector2Array:
	r = clampf(r, 0.0, minf(hx, hy))
	var pts := PackedVector2Array()
	var centers := [
		Vector2(hx - r, hy - r), Vector2(-hx + r, hy - r),
		Vector2(-hx + r, -hy + r), Vector2(hx - r, -hy + r)]
	for c in 4:
		var a0 := c * PI * 0.5
		for i in CORNER_SEG + 1:
			var a := a0 + (PI * 0.5) * (float(i) / CORNER_SEG)
			pts.append(centers[c] + Vector2(cos(a), sin(a)) * r)
	return pts

func _add_strip(st: SurfaceTool, center: Vector3, a2d: PackedVector2Array,
		za: float, b2d: PackedVector2Array, zb: float) -> void:
	var n := a2d.size()
	for i in n:
		var j := (i + 1) % n
		var a0 := center + Vector3(a2d[i].x, a2d[i].y, za)
		var a1 := center + Vector3(a2d[j].x, a2d[j].y, za)
		var b0 := center + Vector3(b2d[i].x, b2d[i].y, zb)
		var b1 := center + Vector3(b2d[j].x, b2d[j].y, zb)
		var u0 := float(i) / n
		var u1 := float(j) / n
		_tri(st, center, a0, a1, b1, Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1))
		_tri(st, center, a0, b1, b0, Vector2(u0, 0), Vector2(u1, 1), Vector2(u0, 1))

func _add_cap(st: SurfaceTool, center: Vector3, ring: PackedVector2Array,
		z: float, hx: float, hy: float, design_uv: bool) -> void:
	var n := ring.size()
	var cen := center + Vector3(0, 0, z)
	var uv_c := _cap_uv(Vector2.ZERO, hx, hy, design_uv)
	for i in n:
		var j := (i + 1) % n
		var p0 := center + Vector3(ring[i].x, ring[i].y, z)
		var p1 := center + Vector3(ring[j].x, ring[j].y, z)
		_tri(st, center, cen, p0, p1, uv_c,
			_cap_uv(ring[i], hx, hy, design_uv), _cap_uv(ring[j], hx, hy, design_uv))

func _cap_uv(p: Vector2, hx: float, hy: float, design_uv: bool) -> Vector2:
	if design_uv:
		# Map the front face to the full 0..1 UV space = the design area.
		return Vector2(0.5 + p.x / (2.0 * hx), 0.5 - p.y / (2.0 * hy))
	return Vector2(0.5 + p.x * 0.02, 0.5 + p.y * 0.02)

## Add a triangle, auto-flipping winding so the face points away from `center`.
func _tri(st: SurfaceTool, center: Vector3, a: Vector3, b: Vector3, c: Vector3,
		ua: Vector2, ub: Vector2, uc: Vector2) -> void:
	var nrm := (b - a).cross(c - a)
	var ref := (a + b + c) / 3.0 - center
	if nrm.dot(ref) < 0.0:
		st.set_uv(ua); st.add_vertex(a)
		st.set_uv(uc); st.add_vertex(c)
		st.set_uv(ub); st.add_vertex(b)
	else:
		st.set_uv(ua); st.add_vertex(a)
		st.set_uv(ub); st.add_vertex(b)
		st.set_uv(uc); st.add_vertex(c)

# ---------------------------------------------------------------------------
#  Small detail meshes
# ---------------------------------------------------------------------------
func _disc(radius: float, segments: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segments:
		var a0 := TAU * float(i) / segments
		var a1 := TAU * float(i + 1) / segments
		var p0 := Vector3(cos(a0), sin(a0), 0) * radius
		var p1 := Vector3(cos(a1), sin(a1), 0) * radius
		st.set_normal(Vector3.FORWARD)
		st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(Vector3.ZERO)
		st.set_uv(Vector2(0.5 + cos(a0) * 0.5, 0.5 + sin(a0) * 0.5)); st.add_vertex(p0)
		st.set_uv(Vector2(0.5 + cos(a1) * 0.5, 0.5 + sin(a1) * 0.5)); st.add_vertex(p1)
	st.generate_normals()
	return st.commit()

func _flat_rrect(hx: float, hy: float, r: float) -> ArrayMesh:
	var ring := _rrect(hx, hy, r)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := ring.size()
	for i in n:
		var j := (i + 1) % n
		st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(Vector3.ZERO)
		st.set_uv(Vector2(0.5 + ring[i].x / (2 * hx), 0.5 - ring[i].y / (2 * hy)))
		st.add_vertex(Vector3(ring[i].x, ring[i].y, 0))
		st.set_uv(Vector2(0.5 + ring[j].x / (2 * hx), 0.5 - ring[j].y / (2 * hy)))
		st.add_vertex(Vector3(ring[j].x, ring[j].y, 0))
	st.generate_normals()
	return st.commit()

# ---------------------------------------------------------------------------
#  Materials — all neutral / blank
# ---------------------------------------------------------------------------
func _clay_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = CLAY
	m.roughness = 0.78          # matte soft-touch
	m.metallic = 0.0
	m.metallic_specular = 0.35
	m.cull_mode = BaseMaterial3D.CULL_BACK
	return m

func _tint_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(TINT.r, TINT.g, TINT.b, 0.65)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.15
	m.metallic = 0.2
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _dark_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = DARK
	m.roughness = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
