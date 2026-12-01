package mui.macros;

#if macro
import haxe.macro.Context;

typedef ExtensionRole = {
	/** The name applications write: `@:surface(MenuBar)`. **/
	var name:String;

	/** The `mui_backend` values the registering library hosts it on. **/
	var hostedBy:Array<String>;

	/** Who registered it, for messages: usually the library's name. **/
	var by:String;
};

/**
	Roles that libraries add to `mui.surface.SurfaceRole`.

	The built-in roles are a closed list, and that is right for them: they are
	what every backend is measured against. A narrower surface — a menu bar
	extra on macOS, a Live Activity, a tray icon — is hosted by a library that
	knows how to put it there, and the library registers it from its own build
	parameters (`extraParams.hxml`, which haxelib adds to every build that says
	`-lib`):

	```
	--macro mui.macros.ExtensionRoles.register("MenuBar", ["sui"], "pavois-extras")
	```

	From then on `@:surface(MenuBar)` is checked exactly like a built-in role:
	an unknown name, a duplicate id, a wrong return type are refused, and a
	backend the library does not host it on is a compile error unless the
	declaration says `optional`. The declaration reaches backends as
	`Tree(Extension("MenuBar"), id, content)`; which backend mounts it, and
	how, is between the library and that backend's extension point.

	An extension role holds a living view tree — the `Tree` contract. A
	library wanting a different content kind (a model, a sampled render) needs
	a constructor in `SurfaceDecl`, which is a framework change and should be.
**/
class ExtensionRoles {
	static var roles:Map<String, ExtensionRole> = new Map();

	public static function register(name:String, hostedBy:Array<String>, ?by:String):Void {
		if (by == null) by = "a library";
		if (!~/^[A-Z][A-Za-z0-9]*$/.match(name)) {
			Context.error('Extension role "$name" (registered by $by) must be an identifier starting with an upper-case letter.',
				Context.currentPos());
			return;
		}
		if (builtIn().contains(name)) {
			Context.error('"$name" is a built-in mui.surface.SurfaceRole; $by cannot register it again.', Context.currentPos());
			return;
		}
		var existing = roles.get(name);
		if (existing != null) {
			// The same library's extraParams can reach a build twice (a haxelib
			// dependency and a direct -lib): an identical registration is the
			// same fact said twice, a different one is a real conflict.
			if (existing.by == by && existing.hostedBy.join(",") == hostedBy.join(","))
				return;
			Context.error('Extension role "$name" is registered twice: by ${existing.by} (hosted on ${existing.hostedBy.join(", ")}) '
				+ 'and by $by (hosted on ${hostedBy.join(", ")}).', Context.currentPos());
			return;
		}
		roles.set(name, {name: name, hostedBy: hostedBy.copy(), by: by});
	}

	public static function get(name:String):Null<ExtensionRole> {
		return roles.get(name);
	}

	public static function names():Array<String> {
		var out = [for (k in roles.keys()) k];
		out.sort((a, b) -> a < b ? -1 : (a > b ? 1 : 0));
		return out;
	}

	/** Every registered role this backend hosts, for a backend's own macros. **/
	public static function hostedOn(backend:String):Array<String> {
		return [for (name in names()) if (roles.get(name).hostedBy.contains(backend)) name];
	}

	static function builtIn():Array<String> {
		return switch (Context.follow(Context.getType("mui.surface.SurfaceRole"))) {
			case TEnum(ref, _): ref.get().names;
			case _: [];
		};
	}
}
#end
