// A click on a modal dialog's backdrop lands on the dialog itself, outside its box; one on the
// panel's padding lands on the dialog too, but inside the box.
export function clickedBackdrop(event, dialog) {
  const box = dialog.getBoundingClientRect()
  const inside = event.clientX >= box.left && event.clientX <= box.right &&
    event.clientY >= box.top && event.clientY <= box.bottom
  return event.target === dialog && !inside
}
