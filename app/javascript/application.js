import { Turbo } from "@hotwired/turbo-rails"
import { Application } from "@hotwired/stimulus"
import "@ui-sdk/web/carousel"
import "@ui-sdk/web/collapsible"
import "@ui-sdk/web/dialog"
import "@ui-sdk/web/segmented-control"
import "@ui-sdk/web/toggle"

import AgendaFilterController from "./controllers/agenda_filter_controller"
import AgendaFavoritesController from "./controllers/agenda_favorites_controller"
import AgendaNowController from "./controllers/agenda_now_controller"
import AgendaPanelController from "./controllers/agenda_panel_controller"
import ColorSchemeController from "./controllers/color_scheme_controller"
import DialogBreakpointController from "./controllers/dialog_breakpoint_controller"
import MenuBreakpointController from "./controllers/menu_breakpoint_controller"
import PageTransitionController from "./controllers/page_transition_controller"
import SlideIntervalController from "./controllers/slide_interval_controller"

window.Stimulus = Application.start()

Stimulus.register('agenda-filter', AgendaFilterController)
Stimulus.register('agenda-favorites', AgendaFavoritesController)
Stimulus.register('agenda-now', AgendaNowController)
Stimulus.register('agenda-panel', AgendaPanelController)
Stimulus.register('color-scheme', ColorSchemeController)
Stimulus.register('dialog-breakpoint', DialogBreakpointController)
Stimulus.register('menu-breakpoint', MenuBreakpointController)
Stimulus.register('page-transition', PageTransitionController)
Stimulus.register('slide-interval', SlideIntervalController)

// JotForm
window.handleIFrameMessage = function(e) {
    if (typeof e.data === 'object') {
        return;
    }

    // Validate origin before processing any commands
    var isJotForm = (e.origin.indexOf("jotform") > -1);
    if (!isJotForm) { return; }

    var args = e.data.split(":");
    let iframe = null;
    if (args.length > 2) {
        iframe = document.getElementById("JotFormIFrame");
    }
    if (!iframe) {
        return;
    }
    switch (args[0]) {
        case "scrollIntoView":
            iframe.scrollIntoView();
            break;
        case "setHeight":
            iframe.style.setProperty("--embed-height", args[1] + "px");
            break;
        case "collapseErrorPage":
            if (iframe.clientHeight > window.innerHeight) {
                iframe.style.setProperty("--embed-height", window.innerHeight + "px");
            }
            break;
        case "reloadPage":
            window.location.reload();
            break;
        case "loadScript":
            var src = args[1];
            if (args.length > 3) {
                src = args[1] + ':' + args[2];
            }
            var script = document.createElement('script');
            script.src = src;
            script.type = 'text/javascript';
            document.body.appendChild(script);
            break;
        case "exitFullscreen":
            if (window.document.exitFullscreen) window.document.exitFullscreen();
            else if (window.document.mozCancelFullScreen) window.document.mozCancelFullScreen();
            else if (window.document.mozCancelFullscreen) window.document.mozCancelFullScreen();
            else if (window.document.webkitExitFullscreen) window.document.webkitExitFullscreen();
            else if (window.document.msExitFullscreen) window.document.msExitFullscreen();
            break;
    }
    if ("contentWindow" in iframe && "postMessage" in iframe.contentWindow) {
        var urls = {
            "docurl": encodeURIComponent(document.URL),
            "referrer": encodeURIComponent(document.referrer)
        };
        iframe.contentWindow.postMessage(JSON.stringify({
            "type": "urls",
            "value": urls
        }), e.origin);
    }
};
if (window.addEventListener) {
    window.addEventListener("message", handleIFrameMessage, false);
} else if (window.attachEvent) {
    window.attachEvent("onmessage", handleIFrameMessage);
}
