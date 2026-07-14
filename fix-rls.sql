-- ============================================
-- 写真日記アプリ - RLS診断＆修復SQL
-- ============================================
-- Supabaseダッシュボードの SQL Editor で実行してください
-- このSQLは最初に診断を行い、その後ポリシーを再作成します

-- ===== 診断 =====
-- 現在のポリシー一覧を表示
SELECT
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd,
  qual,
  with_check
FROM pg_policies
WHERE tablename IN ('posts', 'profiles')
ORDER BY tablename, cmd;

-- ===== 修復 =====
-- 1. postsテーブルのRLSを有効化
ALTER TABLE posts ENABLE ROW LEVEL SECURITY;

-- 2. 既存ポリシーを全て削除
DROP POLICY IF EXISTS "誰でも投稿を閲覧できる" ON posts;
DROP POLICY IF EXISTS "認証ユーザーは自分の投稿を作成できる" ON posts;
DROP POLICY IF EXISTS "認証ユーザーは自分の投稿を更新できる" ON posts;
DROP POLICY IF EXISTS "認証ユーザーは自分の投稿を削除できる" ON posts;
DROP POLICY IF EXISTS "posts_insert_policy" ON posts;
DROP POLICY IF EXISTS "posts_select_policy" ON posts;
DROP POLICY IF EXISTS "posts_update_policy" ON posts;
DROP POLICY IF EXISTS "posts_delete_policy" ON posts;

-- 3. シンプルな英語名のポリシーを再作成
CREATE POLICY "posts_select_policy" ON posts
  FOR SELECT USING (true);

CREATE POLICY "posts_insert_policy" ON posts
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "posts_update_policy" ON posts
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "posts_delete_policy" ON posts
  FOR DELETE USING (auth.uid() = user_id);

-- 4. 確認: 作成後のポリシー一覧
SELECT
  tablename,
  policyname,
  cmd,
  with_check
FROM pg_policies
WHERE tablename = 'posts'
ORDER BY cmd;

-- ===== Storage修復 =====
-- 5. photosバケットの作成（なければ）
INSERT INTO storage.buckets (id, name, public)
VALUES ('photos', 'photos', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- 6. storage.objectsの既存ポリシーを全て削除
DROP POLICY IF EXISTS "誰でも画像を閲覧できる" ON storage.objects;
DROP POLICY IF EXISTS "認証ユーザーは画像をアップロードできる" ON storage.objects;
DROP POLICY IF EXISTS "認証ユーザーは自分の画像を更新できる" ON storage.objects;
DROP POLICY IF EXISTS "認証ユーザーは自分の画像を削除できる" ON storage.objects;
DROP POLICY IF EXISTS "Give users access to own folder" ON storage.objects;
DROP POLICY IF EXISTS "Give users authenticated access" ON storage.objects;
DROP POLICY IF EXISTS "Enable read access for all users" ON storage.objects;
DROP POLICY IF EXISTS "Enable insert access for all users" ON storage.objects;
DROP POLICY IF EXISTS "Enable update access for all users" ON storage.objects;
DROP POLICY IF EXISTS "Enable delete access for all users" ON storage.objects;
DROP POLICY IF EXISTS "storage_select_policy" ON storage.objects;
DROP POLICY IF EXISTS "storage_insert_policy" ON storage.objects;
DROP POLICY IF EXISTS "storage_update_policy" ON storage.objects;
DROP POLICY IF EXISTS "storage_delete_policy" ON storage.objects;

-- 7. シンプルなStorageポリシーを作成
CREATE POLICY "storage_select_policy" ON storage.objects
  FOR SELECT USING (bucket_id = 'photos');

CREATE POLICY "storage_insert_policy" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'photos');

CREATE POLICY "storage_update_policy" ON storage.objects
  FOR UPDATE USING (bucket_id = 'photos' AND owner = auth.uid());

CREATE POLICY "storage_delete_policy" ON storage.objects
  FOR DELETE USING (bucket_id = 'photos' AND owner = auth.uid());

-- 8. 確認
SELECT 'Storage OK' AS status, bucket_id, public FROM storage.buckets WHERE id = 'photos';
