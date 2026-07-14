function PostCard({ post }) {
  const formatDate = (dateStr) => {
    const date = new Date(dateStr)
    return `${date.getFullYear()}年${date.getMonth() + 1}月${date.getDate()}日`
  }

  return (
    <div className="post-card">
      <div className="post-card-image">
        <img src={post.image_url} alt={post.title} loading="lazy" />
      </div>
      <div className="post-card-content">
        <div className="post-card-header">
          <h3 className="post-card-title">{post.title}</h3>
          <span className="post-card-genre">{post.genre}</span>
        </div>
        <p className="post-card-date">{formatDate(post.posted_date)}</p>
        <p className="post-card-body">{post.content}</p>
        <p className="post-card-author">by {post.author_email}</p>
      </div>
    </div>
  )
}

export default PostCard
