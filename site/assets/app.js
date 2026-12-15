async function loadCourses() {
  const res = await fetch('data/courses.json');
  return (await res.json()).courses;
}

async function renderIndex() {
  const courses = await loadCourses();
  document.getElementById('list').innerHTML = courses.map(c =>
    `<div class="card"><h2><a href="${c.page}">${c.title}</a></h2><p>${c.summary}</p></div>`
  ).join('');
}

async function renderCourse(id) {
  const c = (await loadCourses()).find(x => x.id === id);
  document.title = c.title;
  document.getElementById('title').textContent = c.title;
  document.getElementById('summary').textContent = c.summary;
  document.getElementById('sessions').innerHTML = c.sessions.map(s =>
    `<tr><td>${s.name}</td><td>${s.dates}</td><td>${s.mode}</td></tr>`).join('');
  document.getElementById('reviews').innerHTML = c.reviews.map(r => `<li>${r.text}</li>`).join('');
  document.getElementById('photos').innerHTML = c.photos.map(p => `<img src="${p}" alt="課堂照片">`).join('');
}
