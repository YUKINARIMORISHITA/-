import { useState, useEffect } from 'react'
import { supabase } from '../lib/supabaseClient'
import PostForm from '../components/PostForm'
import PostList from '../components/PostList'
import GenreFilter from '../components/GenreFilter'

function Home() {
  const [posts, setPosts] = useState([])
  const [selectedGenre, setSelectedGenre] = useState('全て')
  const [loading, setLoading] = useState(true)

  const fetchPosts = async () => {
    setLoading(true)
    try {
      let query = supabase
        .from('posts')
        .select('*')
        .order('created_at', { ascending: false })

      if (selectedGenre !== '全て') {
        query = query.eq('genre', selectedGenre)
      }

      const { data, error } = await query
      if (error) throw error
      setPosts(data || [])
    } catch (error) {
      console.error('投稿の取得に失敗しました:', error)
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    fetchPosts()
  }, [selectedGenre])

  return (
    <div className="home-page">
      <PostForm onPostCreated={fetchPosts} />
      <GenreFilter
        selectedGenre={selectedGenre}
        onSelectGenre={setSelectedGenre}
      />
      <PostList posts={posts} loading={loading} />
    </div>
  )
}

export default Home
