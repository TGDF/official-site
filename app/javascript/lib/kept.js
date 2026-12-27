// What a page keeps in the visitor's browser for the next visit; each year has its own host, so its own.
// A browser may refuse storage, as in a private window; it then lasts as long as the page.
export function read(key, otherwise) {
  try {
    return JSON.parse(localStorage.getItem(key)) ?? otherwise
  } catch {
    return otherwise
  }
}

export function keep(key, value) {
  try {
    localStorage.setItem(key, JSON.stringify(value))
  } catch {
    // Nothing to keep it in.
  }
}
