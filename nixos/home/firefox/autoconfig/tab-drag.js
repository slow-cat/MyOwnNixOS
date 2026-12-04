(() => {
  try {
    const windowMediator = Components.classes[
      "@mozilla.org/appshell/window-mediator;1"
    ].getService(Components.interfaces.nsIWindowMediator);
    const observerService = Components.classes[
      "@mozilla.org/observer-service;1"
    ].getService(Components.interfaces.nsIObserverService);
    const tabDragAttribute = "cascade-tab-dragging";
    const tabDragFlavor = "application/x-moz-tabbrowser-tab";
    let tabDragSource = null;

    const updateToolbox = (browserWindow) => {
      browserWindow.document.getElementById("navigator-toolbox")
        ?.toggleAttribute(tabDragAttribute, Boolean(tabDragSource));
    };

    const setTabDragSource = (source) => {
      tabDragSource = source;
      for (const browserWindow of windowMediator.getEnumerator("navigator:browser")) {
        updateToolbox(browserWindow);
      }
    };

    const finishTabDrag = () => {
      if (tabDragSource) setTabDragSource(null);
    };

    const attachTabDrag = (browserWindow) => {
      updateToolbox(browserWindow);

      // Firefox adds the tab flavor during its normal dragstart handler.
      const afterBrowserHandlers = { mozSystemGroup: true };
      browserWindow.addEventListener("dragstart", (event) => {
        if (event.dataTransfer?.mozTypesAt(0)[0] === tabDragFlavor) {
          setTabDragSource(browserWindow);
        }
      }, afterBrowserHandlers);
      browserWindow.addEventListener("dragend", finishTabDrag, afterBrowserHandlers);
      browserWindow.addEventListener("drop", finishTabDrag, afterBrowserHandlers);
      browserWindow.addEventListener("unload", () => {
        if (tabDragSource === browserWindow) finishTabDrag();
      }, { once: true });
    };

    observerService.addObserver(
      { observe: attachTabDrag },
      "browser-delayed-startup-finished",
    );
  } catch (error) {
    Components.utils.reportError(error);
  }
})();
