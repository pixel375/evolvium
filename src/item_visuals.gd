extends RefCounted
const NAMES = {"processor":"Processor","processor_mk2":"Processor MK II","capacitor":"Capacitor","resistor":"Resistor","collector":"Collector","cooler":"Cooler","security":"Security chip","extractor":"Extractor","hub":"Supply hub","generator":"Generator","battery":"Battery","regulator":"Regulator"}
const DESCRIPTION = {"processor":"Performs diagnostic and communication work.","processor_mk2":"Research upgrade: lower efficient-action energy cost.","capacitor":"Buffers surplus energy for downstream loads.","resistor":"Dissipates excess energy as heat.","collector":"Harvests ambient power when upstream supply is present.","cooler":"Reduces heat in its parent component.","security":"Monitors nearby components for simulated infection.","extractor":"Collects finite deposits across an extended area.","hub":"Stores materials and fabricates parts locally.","generator":"Produces independent cyclic ambient energy.","battery":"Stores up to 24 energy units with conversion losses.","regulator":"Caps downstream flow and improves link efficiency."}
const COLORS = {"processor":"#5eead4","processor_mk2":"#b6a2ff","capacitor":"#78a6ff","resistor":"#e0bd79","collector":"#91db93","cooler":"#86e7ff","security":"#63d7a0","extractor":"#e5a875","hub":"#d9b5fa","generator":"#f4ce73","battery":"#b5db76","regulator":"#7ebdff","Cu":"#d59163","Si":"#a6baf2","Al":"#ced9e4","Fe":"#a0aab3","C":"#a8b4bd","Co":"#6c8bf5","Ni":"#93d1ab","bits":"#f3ca78","core":"#79ffe3"}
static var cache: Dictionary = {}

static func texture(kind: String) -> Texture2D:
	if cache.has(kind):
		return cache[kind]
	var color: String = COLORS.get(kind,"#95b5c4")
	var body: String = ""
	if kind in ["Cu","Si","Al","Fe","C","Co","Ni"]:
		body = '<path d="M6 15 17 5 28 11 29 25 17 31 5 25Z" fill="%s" fill-opacity=".42" stroke="%s" stroke-width="1.7"/><path d="M6 15 17 19 28 11 M17 19 17 31" fill="none" stroke="%s" stroke-width="1.2"/>' % [color,color,color]
	elif kind == "bits":
		body = '<path d="M18 3 31 10V26L18 33 5 26V10Z" fill="%s" fill-opacity=".18" stroke="%s" stroke-width="1.5"/><path d="M20 7 11 19H17L15 29 25 15H19Z" fill="%s"/>' % [color,color,color]
	else:
		body = '<path d="M3 9H8M3 18H8M3 27H8M28 9H33M28 18H33M28 27H33" stroke="%s" stroke-width="2"/><rect x="8" y="4" width="20" height="28" rx="3" fill="#142730" stroke="%s" stroke-width="1.5"/>' % [color,color]
		match kind:
			"core":
				body += '<circle cx="18" cy="18" r="8" fill="%s" fill-opacity=".3" stroke="%s"/><circle cx="18" cy="18" r="4" fill="%s"/>' % [color,color,color]
			"battery","capacitor":
				body += '<rect x="12" y="9" width="12" height="18" rx="2" fill="none" stroke="%s"/><path d="M15 13H21M15 18H21M15 23H21" stroke="%s" stroke-width="3"/>' % [color,color]
			"generator","collector","cooler":
				body += '<circle cx="18" cy="18" r="8" fill="none" stroke="%s"/><path d="M18 10V18L25 22M18 18 11 22" stroke="%s" stroke-width="2"/>' % [color,color]
			"regulator","resistor":
				body += '<path d="M10 18H13L15 12 18 24 21 12 23 18H26" fill="none" stroke="%s" stroke-width="2"/>' % color
			"extractor","hub":
				body += '<path d="M12 11H16V16H12ZM20 11H24V16H20ZM12 20H16V25H12ZM20 20H24V25H20Z" fill="%s"/>' % color
			"security":
				body += '<path d="M18 9 25 12V19Q24 25 18 28 12 25 11 19V12Z" fill="%s" fill-opacity=".4" stroke="%s"/><path d="m14 18 3 3 5-6" fill="none" stroke="%s" stroke-width="2"/>' % [color,color,color]
			_:
				body += '<rect x="12" y="10" width="12" height="16" rx="2" fill="%s" fill-opacity=".35" stroke="%s"/><circle cx="15" cy="13" r="1.5" fill="%s"/>' % [color,color,color]
	var svg: String = '<svg xmlns="http://www.w3.org/2000/svg" width="36" height="36" viewBox="0 0 36 36">%s</svg>' % body
	var img = Image.new()
	img.load_svg_from_string(svg)
	var tex: Texture2D = ImageTexture.create_from_image(img)
	cache[kind] = tex
	return tex
