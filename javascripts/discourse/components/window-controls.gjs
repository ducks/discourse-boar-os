import Component from "@glimmer/component";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { service } from "@ember/service";
import dConcatClass from "discourse/ui-kit/helpers/d-concat-class";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { themePrefix } from "virtual:theme";

// Close and minimize both hide the main window (the taskbar button brings
// it back); maximize toggles. macOS puts traffic lights on the left with a
// centered title, Windows puts the buttons on the right.
export default class WindowControls extends Component {
  @service boarDesktop;

  get isMac() {
    return settings.desktop_style === "macos";
  }

  @action
  close() {
    this.boarDesktop.closeMain();
  }

  @action
  maximize() {
    this.boarDesktop.toggleMaximized();
  }

  <template>
    <div
      class={{dConcatClass
        "boar-window-bar"
        (if this.isMac "--macos" "--windows")
      }}
    >
      {{#if this.isMac}}
        <div class="boar-window-bar__controls">
          <button
            type="button"
            class="boar-traffic-light --close"
            title={{i18n (themePrefix "window.close")}}
            {{on "click" this.close}}
          >{{dIcon "xmark"}}</button>
          <button
            type="button"
            class="boar-traffic-light --minimize"
            title={{i18n (themePrefix "window.minimize")}}
            {{on "click" this.close}}
          >{{dIcon "minus"}}</button>
          <button
            type="button"
            class="boar-traffic-light --maximize"
            title={{i18n (themePrefix "window.maximize")}}
            {{on "click" this.maximize}}
          >{{dIcon "up-right-and-down-left-from-center"}}</button>
        </div>
        <span class="boar-window-bar__title">{{this.boarDesktop.title}}</span>
      {{else}}
        <span class="boar-window-bar__title">{{this.boarDesktop.title}}</span>
        <div class="boar-window-bar__controls">
          <button
            type="button"
            class="boar-caption-button --minimize"
            title={{i18n (themePrefix "window.minimize")}}
            {{on "click" this.close}}
          >{{dIcon "minus"}}</button>
          <button
            type="button"
            class="boar-caption-button --maximize"
            title={{i18n (themePrefix "window.maximize")}}
            {{on "click" this.maximize}}
          >{{dIcon "far-square"}}</button>
          <button
            type="button"
            class="boar-caption-button --close"
            title={{i18n (themePrefix "window.close")}}
            {{on "click" this.close}}
          >{{dIcon "xmark"}}</button>
        </div>
      {{/if}}
    </div>
  </template>
}
