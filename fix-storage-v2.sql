-- ============================================
-- 写真日記アプリ - Storageポリシー強制設定
-- ============================================
-- Supabase SQL Editorで実行してください

-- 1. storage.objectsでRLSを有効化
ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

-- 2. 既存ポリシーを削除
DROP POLICY IF EXISTS "storage_select_policy" ON storage.objects;
DROP POLICY IF EXISTS "storage_insert_policy" ON storage.objects;
DROP POLICY IF EXISTS "storage_update_policy" ON storage.objects;
DROP POLICY IF EXISTS "storage_delete_policy" ON storage.objects;

-- 3. ロール指定ありでポリシーを作成
CREATE POLICY "storage_select_policy" ON storage.objects
  FOR SELECT
  TO public
  USING (bucket_id = 'photos');

CREATE POLICY "storage_insert_policy" ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'photos');

CREATE POLICY "storage_update_policy" ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (bucket_id = 'photos' AND owner = auth.uid());

CREATE POLICY "storage_delete_policy" ON storage.objects
  FOR DELETE
  TO authenticated
  USING (bucket_id = 'photos' AND owner = auth.uid());

-- 4. 確認
SELECT
  policyname,
  cmd,
  roles,
  with_check
FROM pg_policies
WHERE schemaname = 'storage' AND tablename = 'objects'
ORDER BY cmd;
