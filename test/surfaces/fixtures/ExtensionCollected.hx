import mui.App;
import mui.View;
import mui.ui.Text;
import mui.surface.SurfaceDecl;
import mui.surface.SurfaceRole;

/**
	A role a library registered, declared like a built-in one. The runner
	registers `Tray` as hosted on cui (what a library's extraParams.hxml would
	do) and `Island` as hosted on sui only, which this declaration accepts with
	`optional`. Both arrive as `Tree(Extension(name), id, content)`, and
	`treesOf` finds them by that role.
**/
class ExtensionCollected extends App {
	override function body():View {
		return new Text("body");
	}

	@:surface(Tray)
	function status():View {
		return new Text("tray");
	}

	@:surface(Island, "live", optional)
	function island():View {
		return new Text("island");
	}

	static function main() {
		var app = new ExtensionCollected();
		var all = app.surfaces();
		var tray = [for (t in SurfaceDeclTools.treesOf(all, Extension("Tray"))) t.id];
		var island = [for (t in SurfaceDeclTools.treesOf(all, Extension("Island"))) t.id];
		Sys.println([for (d in all) SurfaceDeclTools.idOf(d)].join(",") + " | tray " + tray.join(",") + " | island " + island.join(","));
	}
}
