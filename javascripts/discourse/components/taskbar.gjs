import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { fn } from "@ember/helper";
import { action } from "@ember/object";
import { getOwner } from "@ember/owner";
import { service } from "@ember/service";
import UserMenu from "discourse/components/user-menu/menu";
import DMenu from "discourse/float-kit/components/d-menu";
import routeAction from "discourse/helpers/route-action";
import { userPath } from "discourse/lib/url";
import DButton from "discourse/ui-kit/d-button";
import DDropdownMenu from "discourse/ui-kit/d-dropdown-menu";
import dAvatar from "discourse/ui-kit/helpers/d-avatar";
import dConcatClass from "discourse/ui-kit/helpers/d-concat-class";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { themePrefix } from "virtual:theme";

const CLOCK_INTERVAL_MS = 15_000;

function t(key) {
  return i18n(themePrefix(`taskbar.${key}`));
}

export default class Taskbar extends Component {
  @service boarDesktop;
  @service currentUser;
  @service router;
  @service siteSettings;

  @tracked now = new Date();

  #clock = setInterval(() => (this.now = new Date()), CLOCK_INTERVAL_MS);

  willDestroy() {
    super.willDestroy(...arguments);
    clearInterval(this.#clock);
  }

  // Chat is a plugin and may be disabled, so its state service is optional.
  get chatStateManager() {
    return getOwner(this).lookup("service:chat-state-manager");
  }

  get showChat() {
    return (
      this.siteSettings.chat_enabled &&
      this.currentUser?.has_chat_enabled &&
      this.chatStateManager
    );
  }

  get chatActive() {
    return (
      this.chatStateManager?.isDrawerActive ||
      this.chatStateManager?.isFullPageActive
    );
  }

  get time() {
    return this.now.toLocaleTimeString([], {
      hour: "numeric",
      minute: "2-digit",
    });
  }

  get unreadCount() {
    return this.currentUser?.all_unread_notifications_count || 0;
  }

  get startLinks() {
    const user = this.currentUser;
    if (!user) {
      return [
        { label: t("about"), icon: "circle-info", url: "/about" },
        { label: t("faq"), icon: "circle-question", url: "/faq" },
      ];
    }

    const links = [
      { label: t("profile"), icon: "user", url: userPath(user.username_lower) },
      {
        label: t("activity"),
        icon: "bars-staggered",
        url: userPath(`${user.username_lower}/activity`),
      },
      {
        label: t("messages"),
        icon: "envelope",
        url: userPath(`${user.username_lower}/messages`),
      },
      {
        label: t("bookmarks"),
        icon: "bookmark",
        url: userPath(`${user.username_lower}/activity/bookmarks`),
      },
      {
        label: t("drafts"),
        icon: "pencil",
        url: userPath(`${user.username_lower}/activity/drafts`),
      },
      {
        label: t("preferences"),
        icon: "gear",
        url: userPath(`${user.username_lower}/preferences`),
      },
    ];

    if (user.staff) {
      links.push({ label: t("admin"), icon: "wrench", url: "/admin" });
    }

    return links;
  }

  @action
  go(url, close) {
    close?.();
    this.router.transitionTo(url);
  }

  @action
  toggleMain() {
    this.boarDesktop.toggleMain();
  }

  // Like a taskbar: clicking an open chat window closes it.
  @action
  openChat() {
    const chat = this.chatStateManager;
    if (chat.isDrawerActive) {
      chat.didCloseDrawer();
      const chatService = getOwner(this).lookup("service:chat");
      if (chatService) {
        chatService.activeChannel = null;
      }
      return;
    }

    if (chat.isDrawerPreferred) {
      chat.prefersDrawer();
    }

    this.router.transitionTo(
      chat.isFullPageActive
        ? chat.lastKnownAppURL || "/"
        : chat.lastKnownChatURL || "/chat"
    );
  }

  @action
  search() {
    this.router.transitionTo("full-page-search");
  }

  <template>
    <div class="boar-taskbar">
      <DMenu
        @identifier="boar-start-menu"
        @placement="top-start"
        @triggerClass="btn-transparent boar-taskbar__start"
        @title={{t "start"}}
        @modalForMobile={{false}}
      >
        <:trigger>
          {{dIcon "fab-discourse"}}
        </:trigger>
        <:content as |args|>
          <div class="boar-start-menu">
            {{#if this.currentUser}}
              <div class="boar-start-menu__user">
                {{dAvatar this.currentUser imageSize="medium"}}
                <span class="boar-start-menu__username">
                  {{this.currentUser.username}}
                </span>
              </div>
            {{/if}}
            <DDropdownMenu as |dropdown|>
              {{#each this.startLinks as |link|}}
                <dropdown.item>
                  <DButton
                    class="btn-transparent boar-start-menu__link"
                    @icon={{link.icon}}
                    @translatedLabel={{link.label}}
                    @action={{fn this.go link.url args.close}}
                  />
                </dropdown.item>
              {{/each}}
              <dropdown.divider />
              {{#if this.currentUser}}
                <dropdown.item>
                  <DButton
                    class="btn-transparent boar-start-menu__link"
                    @icon="right-from-bracket"
                    @translatedLabel={{t "log_out"}}
                    @action={{routeAction "logout"}}
                  />
                </dropdown.item>
              {{else}}
                <dropdown.item>
                  <DButton
                    class="btn-transparent boar-start-menu__link"
                    @icon="right-to-bracket"
                    @translatedLabel={{t "log_in"}}
                    @action={{routeAction "showLogin"}}
                  />
                </dropdown.item>
                <dropdown.item>
                  <DButton
                    class="btn-transparent boar-start-menu__link"
                    @icon="user-plus"
                    @translatedLabel={{t "sign_up"}}
                    @action={{routeAction "showCreateAccount"}}
                  />
                </dropdown.item>
              {{/if}}
            </DDropdownMenu>
          </div>
        </:content>
      </DMenu>

      <div class="boar-taskbar__windows">
        <DButton
          class={{dConcatClass
            "btn-transparent boar-taskbar__window"
            (if this.boarDesktop.mainOpen "--active")
          }}
          @icon="window-maximize"
          @translatedLabel={{this.boarDesktop.title}}
          @action={{this.toggleMain}}
        />
        {{#if this.showChat}}
          <DButton
            class={{dConcatClass
              "btn-transparent boar-taskbar__window"
              (if this.chatActive "--active")
            }}
            @icon="d-chat"
            @translatedLabel={{t "chat"}}
            @action={{this.openChat}}
          />
        {{/if}}
      </div>

      <div class="boar-taskbar__tray">
        <DButton
          class="btn-transparent boar-taskbar__tray-button"
          @icon="magnifying-glass"
          @translatedTitle={{t "search"}}
          @action={{this.search}}
        />

        {{#if this.currentUser}}
          <DMenu
            @identifier="boar-notifications"
            @placement="top-end"
            @triggerClass="btn-transparent boar-taskbar__tray-button"
            @title={{t "notifications"}}
            @modalForMobile={{false}}
          >
            <:trigger>
              {{dIcon "bell"}}
              {{#if this.unreadCount}}
                <span class="boar-taskbar__badge">{{this.unreadCount}}</span>
              {{/if}}
            </:trigger>
            <:content as |args|>
              <div class="boar-notifications-window">
                <UserMenu @closeUserMenu={{args.close}} />
              </div>
            </:content>
          </DMenu>
        {{else}}
          <DButton
            class="btn-primary btn-small"
            @translatedLabel={{t "log_in"}}
            @action={{routeAction "showLogin"}}
          />
        {{/if}}

        <time class="boar-taskbar__clock">{{this.time}}</time>
      </div>
    </div>
  </template>
}
