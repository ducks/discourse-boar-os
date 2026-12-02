import { tracked } from "@glimmer/tracking";
import Service, { service } from "@ember/service";

// Window state for the desktop: whether the main window is open or
// maximized, and its title. Navigating always reopens the main window,
// since that is where the route renders.
export default class BoarDesktop extends Service {
  @service router;
  @service siteSettings;

  @tracked mainOpen = true;
  @tracked mainMaximized = false;
  @tracked title = "";

  #titleObserver;

  constructor() {
    super(...arguments);
    this.router.on("routeDidChange", this.#routeChanged);
    this.#observeTitle();
  }

  willDestroy() {
    super.willDestroy(...arguments);
    this.router.off("routeDidChange", this.#routeChanged);
    this.#titleObserver?.disconnect();
  }

  openMain() {
    this.mainOpen = true;
    this.#sync();
  }

  closeMain() {
    this.mainOpen = false;
    this.#sync();
  }

  toggleMain() {
    this.mainOpen ? this.closeMain() : this.openMain();
  }

  toggleMaximized() {
    this.mainMaximized = !this.mainMaximized;
    this.#sync();
  }

  #routeChanged = () => {
    this.openMain();
    this.#updateTitle();
  };

  #sync() {
    document.body.classList.toggle("boar-main-closed", !this.mainOpen);
    document.body.classList.toggle(
      "boar-main-maximized",
      this.mainOpen && this.mainMaximized
    );
  }

  // Discourse sets document.title per route as "Page - Site"; the window
  // title is the page part. List pages use the bare site title, so fall
  // back to the route's last segment ("discovery.latest" -> "Latest").
  #updateTitle = () => {
    const siteTitle = this.siteSettings.title;
    const full = (document.title || "").replace(/^\(\d+\)\s*/, "");
    const suffix = ` - ${siteTitle}`;

    if (full.endsWith(suffix)) {
      this.title = full.slice(0, -suffix.length);
      return;
    }

    const segment = this.router.currentRouteName?.split(".").pop();
    this.title =
      full === siteTitle && segment && segment !== "index"
        ? segment.charAt(0).toUpperCase() + segment.slice(1)
        : full;
  };

  #observeTitle() {
    this.#updateTitle();

    const titleElement = document.querySelector("title");
    if (titleElement) {
      this.#titleObserver = new MutationObserver(this.#updateTitle);
      this.#titleObserver.observe(titleElement, { childList: true });
    }
  }
}
