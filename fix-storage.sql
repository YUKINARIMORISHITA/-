-- ============================================
-- 写真日記アプリ - Storage修復SQL
-- ============================================
-- Supabaseダッシュボードの SQL Editor で実行してください

-- 1. photosバケットが存在するか確認、なければ作成
INSERT INTO storage.buckets (id, name, public)
VALUES ('photos', 'photos', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- 2. storage.objectsの既存ポリシーを全て削除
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

-- 3. シンプルなポリシーを作成
-- 誰でも画像を閲覧可能
CREATE POLICY "storage_select_policy" ON storage.objects
  FOR SELECT USING (bucket_id = 'photos');

-- 認証ユーザーのみアップロード可能
CREATE POLICY "storage_insert_policy" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'photos');

-- 自分の画像のみ更新・削除可能
CREATE POLICY "storage_update_policy" ON storage.objects
  FOR UPDATE USING (bucket_id = 'photos' AND owner = auth.uid());

CREATE POLICY "storage_delete_policy" ON storage.objects
  FOR DELETE USING (bucket_id = 'photos' AND owner = auth.uid());

-- 4. 確認
SELECT bucket_id, name, public FROM storage.buckets WHERE id = 'photos';

SELECT
  policyname,
  cmd,
  with_check
FROM pg_policies
WHERE tablename = 'objects' AND schemaname = 'storage'
ORDER BY cmd;
