import sublime_plugin
import sublime

PENDING_BUILD = {}


class SaveAndCustomBuildCommand(sublime_plugin.WindowCommand):
    def run(self, build_system):
#        current_os = sublime.platform()
#        arch = sublime.arch()
#        
#        platform = "linux"
#        
#        if current_os == "windows":
#            print("Running on Windows ({})".format(arch))
#            platform = "windows"
#        elif current_os == "osx":
#            print("Running on macOS ({})".format(arch))
#            platform = "osx"
#        elif current_os == "linux":
#            print("Running on Linux ({})".format(arch))
#            platform = "linux"
        view = self.window.active_view()
        if not view:
            return

        # If the file has unsaved changes or has never been saved before
        if view.is_dirty() or not view.file_name():
            PENDING_BUILD[view.id()] = build_system
            view.run_command("save")
        else:
            # Already saved: run the build immediately
            self.window.run_command("set_build_system", {"file": build_system})
            self.window.run_command("build")


class TriggerBuildAfterSaveListener(sublime_plugin.EventListener):
    def on_post_save(self, view):
        build_system = PENDING_BUILD.pop(view.id(), None)
        if build_system and view.window():
            view.window().run_command("set_build_system", {"file": build_system})
            view.window().run_command("build")

