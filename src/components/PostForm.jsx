import { useState, useEffect } from 'react'
import { supabase } from '../lib/supabaseClient'

function PostForm({ onPostCreated }) {
  const [title, setTitle] = useState('')
  const [content, setContent] = useState('')
  const [genre, setGenre] = useState('風景')
  const [image, setImage] = useState(null)
  const [imagePreview, setImagePreview] = useState(null)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState(null)
  const [hasPostedToday, setHasPostedToday] = useState(false)
  const [checking, setChecking] = useState(true)

  useEffect(() => {
    checkTodayPost()
    // クリーンアップ: プレビューURLを解放
    return () => {
      if (imagePreview) URL.revokeObjectURL(imagePreview)
    }
  }, [])

  const checkTodayPost = async () => {
    try {
      const { data: { user }, error: userError } = await supabase.auth.getUser()
      if (userError || !user) {
        setChecking(false)
        return
      }
      const today = new Date().toISOString().split('T')[0]

      const { data } = await supabase
        .from('posts')
        .select('id')
        .eq('user_id', user.id)
        .eq('posted_date', today)
        .maybeSingle()

      setHasPostedToday(!!data)
    } catch (err) {
      console.error('Error checking today post:', err)
    } finally {
      setChecking(false)
    }
  }

  const handleImageChange = (e) => {
    const file = e.target.files[0]
    if (file) {
      if (imagePreview) URL.revokeObjectURL(imagePreview)
      setImage(file)
      setImagePreview(URL.createObjectURL(file))
    }
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    setLoading(true)
    setError(null)

    try {
      const { data: { user }, error: userError } = await supabase.auth.getUser()
      if (userError || !user) {
        throw new Error('ユーザー認証が確認できません。再度ログインしてください。')
      }

      // Supabase Storageに画像をアップロード
      const fileExt = image.name.split('.').pop()
      const fileName = `${Date.now()}_${Math.random().toString(36).substring(2)}.${fileExt}`
      const filePath = `${user.id}/${fileName}`

      const { error: uploadError } = await supabase.storage
        .from('photos')
        .upload(filePath, image, {
          cacheControl: '3600',
          upsert: false,
          contentType: image.type,
        })

      if (uploadError) {
        console.error('Upload error details:', uploadError)
        throw new Error(
          '【画像アップロード失敗】' + uploadError.message +
          (uploadError.statusCode ? ' (status: ' + uploadError.statusCode + ')' : '')
        )
      }

      // アップロードした画像の公開URLを取得
      const { data: { publicUrl } } = supabase.storage
        .from('photos')
        .getPublicUrl(filePath)

      // 投稿データを保存
      const today = new Date().toISOString().split('T')[0]

      const { error: postError } = await supabase
        .from('posts')
        .insert({
          user_id: user.id,
          author_email: user.email,
          title,
          content,
          genre,
          image_url: publicUrl,
          posted_date: today,
        })

      if (postError) {
        throw new Error('【投稿保存失敗】' + postError.message)
      }

      // フォームをリセット
      setTitle('')
      setContent('')
      setGenre('風景')
      if (imagePreview) URL.revokeObjectURL(imagePreview)
      setImage(null)
      setImagePreview(null)
      setHasPostedToday(true)

      if (onPostCreated) onPostCreated()
    } catch (error) {
      setError(error.message)
    } finally {
      setLoading(false)
    }
  }

  if (checking) {
    return <div className="loading-container"><div className="loading-spinner"></div></div>
  }

  if (hasPostedToday) {
    return (
      <div className="already-posted">
        <p className="already-posted-title">今日はすでに投稿済みです</p>
        <p className="already-posted-subtitle">また明日お会いしましょう！</p>
      </div>
    )
  }

  return (
    <form onSubmit={handleSubmit} className="post-form">
      <h2 className="post-form-title">今日の一枚を投稿</h2>

      <div className="form-group">
        <label>写真</label>
        <input
          type="file"
          accept="image/*"
          onChange={handleImageChange}
          required
          className="file-input"
        />
        {imagePreview && (
          <img src={imagePreview} alt="プレビュー" className="image-preview" />
        )}
      </div>

      <div className="form-group">
        <label htmlFor="title">タイトル</label>
        <input
          id="title"
          type="text"
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="タイトルを入力"
          required
          maxLength={100}
        />
      </div>

      <div className="form-group">
        <label htmlFor="content">本文</label>
        <textarea
          id="content"
          value={content}
          onChange={(e) => setContent(e.target.value)}
          placeholder="今日の出来事を書き留めてください"
          required
          rows={4}
        />
      </div>

      <div className="form-group">
        <label htmlFor="genre">ジャンル</label>
        <select id="genre" value={genre} onChange={(e) => setGenre(e.target.value)}>
          <option value="風景">風景</option>
          <option value="食事">食事</option>
          <option value="趣味">趣味</option>
          <option value="スポーツ">スポーツ</option>
          <option value="ペット">ペット</option>
          <option value="旅行">旅行</option>
          <option value="その他">その他</option>
        </select>
      </div>

      {error && <p className="error-message">{error}</p>}

      <button type="submit" className="btn-primary" disabled={loading}>
        {loading ? '投稿中...' : '投稿する'}
      </button>
    </form>
  )
}

export default PostForm
