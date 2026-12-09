import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import GObject from 'gi://GObject';

import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

const A11Y_SCHEMA = 'org.gnome.desktop.a11y.keyboard';
const STICKY_KEYS_ENABLE = 'stickykeys-enable';
const VICINAE_TOGGLE = 'vicinae toggle';

export default class VicinaeSuperKey extends Extension {
    constructor(metadata) {
        super(metadata);
        this._a11ySettings = null;
        this._overlayKeyId = 0;
        this._nativeHandlerId = 0;
        this._startupCompleteId = 0;
    }

    enable() {
        this._a11ySettings = new Gio.Settings({schema_id: A11Y_SCHEMA});

        this._blockNativeOverlayHandler();

        this._overlayKeyId = global.display.connect('overlay-key', () => {
            this._onOverlayKey();
        });

        if (Main.layoutManager._startingUp) {
            this._startupCompleteId = Main.layoutManager.connect(
                'startup-complete',
                () => {
                    this._startupCompleteId = 0;
                    this._blockNativeOverlayHandler();
                }
            );
        }
    }

    _blockNativeOverlayHandler() {
        if (this._nativeHandlerId)
            return;

        const handlerId = GObject.signal_handler_find(
            global.display,
            {signalId: 'overlay-key'}
        );

        if (handlerId > 0) {
            global.display.block_signal_handler(handlerId);
            this._nativeHandlerId = handlerId;
        }
    }

    _onOverlayKey() {
        if (this._a11ySettings?.get_boolean(STICKY_KEYS_ENABLE))
            return;

        // Hiding the overview during GNOME's startup animation deadlocks
        // ensureAllocation() and leaves the startup cover pane reactive.
        if (!Main.layoutManager._startingUp &&
            Main.overview.visibleTarget &&
            !Main.overview.animationInProgress) {
            Main.overview.hide();
        }

        this._spawnVicinaeToggle();
    }

    _spawnVicinaeToggle() {
        const [ok, argv] = GLib.shell_parse_argv(VICINAE_TOGGLE);
        if (!ok) {
            console.error('vicinae-superkey: cannot parse vicinae command');
            return;
        }

        try {
            const proc = new Gio.Subprocess({argv});
            proc.init(null);
        } catch (error) {
            console.error(`vicinae-superkey: cannot spawn vicinae: ${error}`);
        }
    }

    disable() {
        if (this._startupCompleteId) {
            Main.layoutManager.disconnect(this._startupCompleteId);
            this._startupCompleteId = 0;
        }

        if (this._overlayKeyId) {
            global.display.disconnect(this._overlayKeyId);
            this._overlayKeyId = 0;
        }

        if (this._nativeHandlerId) {
            global.display.unblock_signal_handler(this._nativeHandlerId);
            this._nativeHandlerId = 0;
        }

        this._a11ySettings = null;
    }
}
