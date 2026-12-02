import { apiInitializer } from "discourse/lib/api";
import DesktopIcons from "../components/desktop-icons";

export default apiInitializer((api) => {
  api.renderInOutlet("before-main-outlet", DesktopIcons);
});
