-- ============================================
-- 写真日記アプリ - RLSポリシー修復用SQL
-- ============================================
-- Supabaseダッシュボードの SQL Editor で実行してください
-- このSQLは既存のポリシーを削除して再作成します

-- 1. postsテーブルの既存ポリシーを削除して再作成
DROP POLICY IF EXISTS "誰でも投稿を閲覧できる" ON posts;
DROP POLICY IF EXISTS "認証ユーザーは自分の投稿を作成できる" ON posts;
DROP POLICY IF EXISTS "認証ユーザーは自分の投稿を更新できる" ON posts;
DROP POLICY IF EXISTS "認証ユーザーは自分の投稿を削除できる" ON posts;

-- 全ユーザーが投稿を閲覧可能
CREATE POLICY "誰でも投稿を閲覧できる" ON posts
  FOR SELECT USING (true);

-- 認証ユーザーのみ投稿作成可能、user_idはauth.uid()と一致必須
CREATE POLICY "認証ユーザーは自分の投稿を作成できる" ON posts
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- 本人のみ更新可能
CREATE POLICY "認証ユーザーは自分の投稿を更新できる" ON posts
  FOR UPDATE USING (auth.uid() = user_id);

-- 本人のみ削除可能
CREATE POLICY "認証ユーザーは自分の投稿を削除できる" ON posts
  FOR DELETE USING (auth.uid() = user_id);

-- 2. profilesテーブルの既存ポリシーを削除して再作成
DROP POLICY IF EXISTS "誰でもプロフィールを閲覧できる" ON profiles;
DROP POLICY IF EXISTS "認証ユーザーは自分のプロフィールを更新できる" ON profiles;

CREATE POLICY "誰でもプロフィールを閲覧できる" ON profiles
  FOR SELECT USING (true);

CREATE POLICY "認証ユーザーは自分のプロフィールを更新できる" ON profiles
  FOR UPDATE USING (auth.uid() = id);

-- 3. Storageの既存ポリシーを削除して再作成
DROP POLICY IF EXISTS "誰でも画像を閲覧できる" ON storage.objects;
DROP POLICY IF EXISTS "認証ユーザーは画像をアップロードできる" ON storage.objects;
DROP POLICY IF EXISTS "認証ユーザーは自分の画像を更新できる" ON storage.objects;
DROP POLICY IF EXISTS "認証ユーザーは自分の画像を削除できる" ON storage.objects;

CREATE POLICY "誰でも画像を閲覧できる" ON storage.objects
  FOR SELECT USING (bucket_id = 'photos');

CREATE POLICY "認証ユーザーは画像をアップロードできる" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'photos' AND auth.role() = 'authenticated');

CREATE POLICY "認証ユーザーは自分の画像を更新できる" ON storage.objects
  FOR UPDATE USING (bucket_id = 'photos' AND owner = auth.uid());

CREATE POLICY "認証ユーザーは自分の画像を削除できる" ON storage.objects
  FOR DELETE USING (bucket_id = 'photos' AND owner = auth.uid());
