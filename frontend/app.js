// Ask the backend and show its answer
async function askBackend() {
  // Send a GET request to the backend
  const response = await fetch("/api/hello");
  // Read the answer as text
  const text = await response.text();
  // Find the paragraph with id="answer" on the page
  const paragraph = document.getElementById("answer");
  // Put the answer into it
  paragraph.textContent = text;
}

// Run the function when the page opens
askBackend();
