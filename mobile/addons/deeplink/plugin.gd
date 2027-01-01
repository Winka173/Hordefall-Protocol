@tool
extends EditorPlugin
# The browser comes back from sign-in through one link. Android only opens the game for it when the manifest says so.
var exporter

class Link extends EditorExportPlugin:
	func _get_name():return "HordefallDeepLink"
	func _supports_platform(platform):return platform is EditorExportPlatformAndroid
	func _get_android_manifest_activity_element_contents(_platform,_debug):
		return '<intent-filter><action android:name="android.intent.action.VIEW" /><category android:name="android.intent.category.DEFAULT" /><category android:name="android.intent.category.BROWSABLE" /><data android:scheme="com.apps.winka.hordefall" android:host="login-callback" /></intent-filter>\n'

func _enter_tree():
	exporter=Link.new()
	add_export_plugin(exporter)

func _exit_tree():
	remove_export_plugin(exporter)
	exporter=null
