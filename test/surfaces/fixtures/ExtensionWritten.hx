import mui.App;
import mui.View;
import mui.ui.Text;

/** `Extension` is the carrier, not a role to write. **/
class ExtensionWritten extends App {
	override function body():View {
		return new Text("body");
	}

	@:surface(Extension)
	function nope():View {
		return new Text("nope");
	}

	static function main() {
		new ExtensionWritten();
	}
}
