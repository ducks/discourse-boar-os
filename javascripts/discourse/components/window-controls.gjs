import Component from "@glimmer/component";
import { action } from "@ember/object";
import { service } from "@ember/service";
import DButton from "discourse/ui-kit/d-button";
import { i18n } from "discourse-i18n";
import { themePrefix } from "virtual:theme";

export default class WindowControls extends Component {
  @service boarDesktop;

  @action
  maximize() {
    this.boarDesktop.toggleMaximized();
  }

  @action
  close() {
    this.boarDesktop.closeMain();
  }

  <template>
    <div class="boar-window-bar">
      <span class="boar-window-bar__title">{{this.boarDesktop.title}}</span>
      <div class="boar-window-bar__controls">
        <DButton
          class="btn-transparent boar-window-bar__button"
          @icon="far-square"
          @translatedTitle={{i18n (themePrefix "window.maximize")}}
          @action={{this.maximize}}
        />
        <DButton
          class="btn-transparent boar-window-bar__button --close"
          @icon="xmark"
          @translatedTitle={{i18n (themePrefix "window.close")}}
          @action={{this.close}}
        />
      </div>
    </div>
  </template>
}
