import Component from "@glimmer/component";
import { service } from "@ember/service";
import { htmlSafe } from "@ember/template";
import getURL from "discourse/lib/get-url";
import dConcatClass from "discourse/ui-kit/helpers/d-concat-class";
import dIcon from "discourse/ui-kit/helpers/d-icon";

export default class DesktopIcons extends Component {
  @service currentUser;
  @service router;
  @service site;

  get links() {
    return (settings.desktop_icons || [])
      .filter((link) => !link.logged_in_only || this.currentUser)
      .map((link) => ({
        label: link.label,
        icon: link.icon,
        url: link.url,
        href: getURL(link.url),
      }));
  }

  get categories() {
    if (!settings.category_icons) {
      return [];
    }

    return (this.site.categories || [])
      .filter((category) => !category.parent_category_id)
      .slice(0, settings.category_icons)
      .map((category) => ({
        label: category.displayName || category.name,
        url: category.url,
        href: getURL(category.url),
        style: htmlSafe(`--boar-folder-color: #${category.color}`),
      }));
  }

  isActive = (url) => {
    const current = this.router.currentURL?.split("?")[0];
    if (!current) {
      return false;
    }
    return url === "/" ? current === "/" : current.startsWith(url);
  };

  <template>
    <nav class="boar-desktop">
      <ul class="boar-desktop__column --left">
        {{#each this.links as |link|}}
          <li>
            <a
              href={{link.href}}
              class={{dConcatClass
                "boar-desktop-icon"
                (if (this.isActive link.url) "--active")
              }}
            >
              <span class="boar-desktop-icon__tile">{{dIcon link.icon}}</span>
              <span class="boar-desktop-icon__label">{{link.label}}</span>
            </a>
          </li>
        {{/each}}
      </ul>

      {{#if this.categories.length}}
        <ul class="boar-desktop__column --right">
          {{#each this.categories as |category|}}
            <li>
              <a
                href={{category.href}}
                style={{category.style}}
                class={{dConcatClass
                  "boar-desktop-icon"
                  "--folder"
                  (if (this.isActive category.url) "--active")
                }}
              >
                <span class="boar-desktop-icon__tile">{{dIcon "folder"}}</span>
                <span class="boar-desktop-icon__label">{{category.label}}</span>
              </a>
            </li>
          {{/each}}
        </ul>
      {{/if}}
    </nav>
  </template>
}
