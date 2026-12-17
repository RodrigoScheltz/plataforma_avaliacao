-- Adiciona coluna is_active para desativação de usuários sem exclusão
ALTER TABLE public.users
ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;
