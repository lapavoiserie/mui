import mui.App;
import mui.View;
import mui.ui.Text;

/** A library's role on a backend the library does not host it on: refused, naming the library. **/
class ExtensionUnhosted extends App {
	override function body():View {
		return new Text("body");
	}

	@:surface(Island)
	function island():View {
		return new Text("nowhere");
	}

	static function main() {
		new ExtensionUnhosted();
	}
}
