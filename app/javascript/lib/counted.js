// Writes a number into a part's text, from the singular and plural forms the server left on it.
export function count(part, number) {
  part.textContent = number === 1 ? part.dataset.one : part.dataset.other.replace("{count}", number)
}
