import { apiInitializer } from "discourse/lib/api";
import DesktopIcons from "../components/desktop-icons";
import Taskbar from "../components/taskbar";
import WindowControls from "../components/window-controls";

export default apiInitializer((api) => {
  api.renderInOutlet("before-main-outlet", DesktopIcons);
  api.renderInOutlet("before-main-outlet", Taskbar);
  api.renderInOutlet("above-main-container", WindowControls);
});
