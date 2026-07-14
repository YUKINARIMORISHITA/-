const GENRES = ['全て', '風景', '食事', '趣味', 'スポーツ', 'ペット', '旅行', 'その他']

function GenreFilter({ selectedGenre, onSelectGenre }) {
  return (
    <div className="genre-filter">
      {GENRES.map((genre) => (
        <button
          key={genre}
          className={`genre-button ${selectedGenre === genre ? 'active' : ''}`}
          onClick={() => onSelectGenre(genre)}
        >
          {genre}
        </button>
      ))}
    </div>
  )
}

export default GenreFilter
