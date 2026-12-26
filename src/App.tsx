const categories = [
  'Realistic Humans', 'Cartoon', 'Anime', '2D Illustration', '3D Characters',
  'Game Characters', 'Fantasy', 'Superheroes', 'Animals', 'Historical',
  'Fictional', 'AI Characters',
]

export default function App() {
  return (
    <main className="app-shell">
      <header className="topbar">
        <a className="brand" href="/" aria-label="TIKORA Characters home">
          <span className="brand-mark">T</span>
          <span>TIKORA <strong>CHARACTERS</strong></span>
        </a>
        <span className="status">Library foundation</span>
      </header>

      <section className="hero">
        <p className="eyebrow">THE SHARED TIKORA CHARACTER ECOSYSTEM</p>
        <h1>Every character.<br /><span>One connected library.</span></h1>
        <p className="intro">A central home for discovering, creating, organizing, and managing characters and their authorized assets across TIKORA.</p>
        <div className="hero-actions">
          <button type="button" disabled>Character Studio · Coming in a later phase</button>
          <span>Core foundation in development</span>
        </div>
      </section>

      <section className="library-section" aria-labelledby="categories-title">
        <div className="section-heading">
          <div><p className="eyebrow">EXPLORE THE LIBRARY</p><h2 id="categories-title">Character categories</h2></div>
          <span className="category-count">{categories.length} starting categories</span>
        </div>
        <div className="category-grid">
          {categories.map((category, index) => (
            <article className="category-card" key={category}>
              <span className="category-index">{String(index + 1).padStart(2, '0')}</span>
              <h3>{category}</h3>
              <p>Category framework planned</p>
            </article>
          ))}
        </div>
      </section>

      <footer>One shared character foundation for TIKORA Profiles, Live, GameWave, Academy, MeetWave, and Creator Studio.</footer>
    </main>
  )
}
