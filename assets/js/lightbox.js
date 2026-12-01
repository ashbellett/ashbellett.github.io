// Opens a screenshot in a .shot-gallery full size over the dimmed page, in
// the viewer of _includes/lightbox.html. The viewer is a modal <dialog>, like
// the menu, so the browser moves focus into it, closes it with Escape and
// hands focus back to the screenshot. Without this script the screenshots are
// plain images.
(function () {
  var viewer = document.querySelector(".lightbox");
  var shots = document.querySelectorAll(".shot-gallery img");
  if (!viewer || shots.length === 0) {
    return;
  }
  var image = viewer.querySelector(".lightbox-image");
  var caption = viewer.querySelector(".lightbox-caption");

  function show(shot) {
    var figure = shot.closest("figure");
    var label = figure && figure.querySelector("figcaption");
    image.src = shot.currentSrc || shot.src;
    image.alt = shot.alt;
    // The screenshot's own size, so the viewer keeps its shape while it loads
    image.setAttribute("width", shot.getAttribute("width") || "");
    image.setAttribute("height", shot.getAttribute("height") || "");
    caption.textContent = label ? label.textContent : "";
    caption.hidden = caption.textContent === "";
    viewer.showModal();
  }

  // Each screenshot becomes a button, so it can be reached and opened from
  // the keyboard. Its alt text names the button.
  shots.forEach(function (shot) {
    var button = document.createElement("button");
    button.type = "button";
    button.className = "shot-open";
    button.setAttribute("aria-haspopup", "dialog");
    shot.parentNode.insertBefore(button, shot);
    button.appendChild(shot);
    button.addEventListener("click", function () {
      show(shot);
    });
  });

  // The panel fills the dialog, so a click anywhere, on the screenshot, the
  // dimmed backdrop or the close button, closes it
  viewer.addEventListener("click", function () {
    viewer.close();
  });

  // Closes the viewer as the page is left, so the page restored by the Back
  // button does not show it open
  window.addEventListener("pagehide", function () {
    viewer.close();
  });
})();
