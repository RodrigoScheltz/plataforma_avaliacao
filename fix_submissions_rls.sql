-- Adiciona colunas student_name e student_profile caso não existam
ALTER TABLE public.submissions
ADD COLUMN IF NOT EXISTS student_name TEXT,
ADD COLUMN IF NOT EXISTS student_profile TEXT;

-- Garante permissões e políticas RLS para a tabela submissions
ALTER TABLE public.submissions ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.submissions TO authenticated;

-- Alunos e gestores autenticados podem inserir suas próprias respostas
DROP POLICY IF EXISTS "Users can insert own submissions" ON public.submissions;
CREATE POLICY "Users can insert own submissions"
ON public.submissions
FOR INSERT
TO authenticated
WITH CHECK (student_id = auth.uid());

-- Alunos podem ver suas próprias respostas; gestores podem ver todas
DROP POLICY IF EXISTS "Users can view submissions" ON public.submissions;
CREATE POLICY "Users can view submissions"
ON public.submissions
FOR SELECT
TO authenticated
USING (
  student_id = auth.uid()
  OR EXISTS (
    SELECT 1 FROM public.users u
    WHERE u.id = auth.uid() AND u.role = 'EVALUATOR'
  )
);

-- Gestores podem atualizar (corrigir) qualquer resposta
DROP POLICY IF EXISTS "Evaluators can update submissions" ON public.submissions;
CREATE POLICY "Evaluators can update submissions"
ON public.submissions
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

-- Gestores podem excluir respostas (ex: perfil Teste)
DROP POLICY IF EXISTS "Evaluators can delete submissions" ON public.submissions;
CREATE POLICY "Evaluators can delete submissions"
ON public.submissions
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.users u
    WHERE u.id = auth.uid() AND u.role = 'EVALUATOR'
  )
);
