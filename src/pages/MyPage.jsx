import { useState, useEffect } from 'react'
import { supabase } from '../lib/supabaseClient'
import PostList from '../components/PostList'

function MyPage() {
  const [posts, setPosts] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchMyPosts()
  }, [])

  const fetchMyPosts = async () => {
    setLoading(true)
    try {
      const { data: { user } } = await supabase.auth.getUser()

      const { data, error } = await supabase
        .from('posts')
        .select('*')
        .eq('user_id', user.id)
        .order('created_at', { ascending: false })

      if (error) throw error
      setPosts(data || [])
    } catch (error) {
      console.error('自分の投稿の取得に失敗しました:', error)
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="mypage">
      <h2 className="page-title">マイページ</h2>
      <p className="page-subtitle">あなたが投稿した日記一覧</p>
      <PostList posts={posts} loading={loading} />
    </div>
  )
}

export default MyPage
