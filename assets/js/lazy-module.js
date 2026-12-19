// Imports an interactive figure's module when the figure comes near the
// viewport, so a page doesn't download the module until its reader scrolls
// that far. A figure names its module's address in data-module. Until the
// module has run, and if it fails, the figure's static content shows.
(function () {
  var observer = new IntersectionObserver(
    function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) {
          return;
        }
        observer.unobserve(entry.target);
        import(entry.target.dataset.module).catch(function (error) {
          console.error("Could not load " + entry.target.dataset.module, error);
        });
      });
    },
    // A little ahead of the figure, so the module has often run by the time
    // the figure is on screen
    { rootMargin: "200px 0px" }
  );
  document.querySelectorAll("[data-module]").forEach(function (figure) {
    observer.observe(figure);
  });
})();
