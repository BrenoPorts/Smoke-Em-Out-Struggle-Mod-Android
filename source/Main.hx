package;

import androidmanager.callback.Callback;
import androidmanager.view.Window;
import flixel.FlxG;
import flixel.FlxGame;
import flixel.FlxState;
import haxe.CallStack;
import lime.app.Application;
import mobile.MobileInput;
import mobile.StorageUtil;
import openfl.Lib;
import openfl.display.FPS;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.events.UncaughtErrorEvent;
import sys.io.File;

class Main extends Sprite
{
	var gameWidth:Int = 1280;
	var gameHeight:Int = 720;
	var initialState:Class<FlxState> = TitleState;
	var framerate:Int = 60;
	var skipSplash:Bool = true;
	var startFullscreen:Bool = true;

	var game:FlxGame;
	var fpsCounter:FPS;

	public static function main():Void
	{
		Lib.current.addChild(new Main());
	}

	public function new()
	{
		super();

		if (stage != null)
			init();
		else
			addEventListener(Event.ADDED_TO_STAGE, init);
	}

	function init(?E:Event):Void
	{
		if (hasEventListener(Event.ADDED_TO_STAGE))
			removeEventListener(Event.ADDED_TO_STAGE, init);

		setupGame();
	}

	function setupGame():Void
	{
		Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onCrash);

		game = new FlxGame(gameWidth, gameHeight, initialState, framerate, framerate, skipSplash, startFullscreen);
		addChild(game);

		fpsCounter = new FPS(0, 0, 0xFFFFFF);
		addChild(fpsCounter);

		stage.addEventListener(Event.RESIZE, onResize);
		onResize();

		Window.keepScreenOn = true;
		Window.immersive = true;
		Callback.init();
		Callback.onPause.add(onAppPause);

		FlxG.mouse.visible = false;
		FlxG.android.preventDefaultKeys = [BACK];
		MobileInput.init();
	}

	function onResize(?event:Event):Void
	{
		if (fpsCounter == null)
			return;

		var scale:Float = Math.min(stage.stageWidth / gameWidth, stage.stageHeight / gameHeight);
		var offsetX:Float = (stage.stageWidth - gameWidth * scale) / 2;
		var offsetY:Float = (stage.stageHeight - gameHeight * scale) / 2;

		fpsCounter.scaleX = fpsCounter.scaleY = scale * 1.5;
		fpsCounter.x = offsetX + 10 * scale;
		fpsCounter.y = offsetY + 6 * scale;
	}

	function onAppPause():Void
	{
		if (Std.isOfType(FlxG.state, PlayState) && FlxG.state.subState == null)
			MobileInput.inject(PAUSE);
	}

	function onCrash(event:UncaughtErrorEvent):Void
	{
		var message:String = Std.string(event.error) + '\n\n' + CallStack.toString(CallStack.exceptionStack(true));

		try
		{
			File.saveContent(StorageUtil.getCrashPath() + 'crash-' + Date.now().getTime() + '.txt', message);
		}
		catch (e:Dynamic) {}

		Application.current.window.alert(message, 'FNF: Smoke \'Em Out Struggle crashed');
		Sys.exit(1);
	}
}
