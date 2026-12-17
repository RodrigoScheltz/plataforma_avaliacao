-- Adiciona coluna is_active para desativação de usuários sem exclusão
ALTER TABLE public.users
ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;

-- Permite que gestores (EVALUATOR) atualizem o status de usuários na tabela public.users
DROP POLICY IF EXISTS "Evaluators can update users" ON public.users;
CREATE POLICY "Evaluators can update users"
ON public.users
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.users u
    WHERE u.id = auth.uid() AND u.role = 'EVALUATOR'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.users u
    WHERE u.id = auth.uid() AND u.role = 'EVALUATOR'
  )
);
