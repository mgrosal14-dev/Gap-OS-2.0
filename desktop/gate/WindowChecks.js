// Runs inside KWin. Each action is verified after Qt has had time to commit
// the resulting Wayland configuration.
const title = "GAP Gate Test Window";
const timer = new QTimer();
let window;
let originalDesktop;
let originalGeometry;
let step = 0;

function check(name, passed, detail) {
    console.log("GAP_WM_RESULT " + name + " " + (passed ? "PASS" : "FAIL") + " " + detail);
}

function geometry() {
    const frame = window.frameGeometry;
    return [frame.x, frame.y, frame.width, frame.height].join(",");
}

const steps = [
    () => {
        window = workspace.windowList().find(candidate => candidate.captionNormal === title);
        check("window-create", Boolean(window), title);
        if (!window) {
            step = steps.length;
            return;
        }
        originalGeometry = { x: window.x, y: window.y, width: window.width, height: window.height };
        window.frameGeometry = { x: 72, y: 114, width: window.width, height: window.height };
    },
    () => {
        check("window-move", window.x === 72 && window.y === 114 &&
            (originalGeometry.x !== 72 || originalGeometry.y !== 114), geometry());
        window.frameGeometry = { x: 72, y: 114, width: 640, height: 410 };
    },
    () => {
        check("window-resize", window.width === 640 && window.height === 410 &&
            (originalGeometry.width !== 640 || originalGeometry.height !== 410), geometry());
        workspace.activeWindow = window;
        workspace.slotWindowMaximize();
    },
    () => {
        // KWin's full maximize mode has both the vertical and horizontal bits set.
        check("window-maximize", window.maximizeMode === 3 && window.width > 640, geometry());
        workspace.slotWindowMaximize();
    },
    () => {
        check("window-unmaximize", window.maximizeMode === 0 && window.width === 640, geometry());
        workspace.slotWindowMinimize();
    },
    () => {
        check("window-minimize", window.minimized && !window.active, geometry());
        window.minimized = false;
        workspace.activeWindow = window;
    },
    () => {
        check("window-unminimize", !window.minimized && window.active, geometry());
        originalDesktop = workspace.currentDesktop;
        workspace.slotSwitchDesktopNext();
    },
    () => {
        check("desktop-switch-away", workspace.desktops.length > 1 &&
            workspace.currentDesktop !== originalDesktop && !window.active,
            "desktops=" + workspace.desktops.length);
        workspace.currentDesktop = originalDesktop;
    },
    () => {
        check("desktop-switch-back", workspace.currentDesktop === originalDesktop && window.active,
            "focused=" + window.active);
    },
];

timer.interval = 750;
timer.timeout.connect(() => {
    try {
        steps[step++]();
    } catch (error) {
        check("script", false, String(error));
        step = steps.length;
    }
    if (step === steps.length) {
        timer.stop();
        console.log("GAP_WM_DONE");
    }
});
timer.start();
