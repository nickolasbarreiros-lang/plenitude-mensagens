# Plenitude Mensagens

Sistema da Livraria Plenitude para cadastrar clientes, organizá-los em públicos e enviar mensagens pelo WhatsApp, uma a uma, com confirmação manual. Não há disparo automático.

É uma página única (`index.html`) que guarda os dados no [Supabase](https://supabase.com).

## O que o sistema faz

- **Clientes:** cadastro com consentimento, descadastro e marca "Sem WhatsApp"; botão para abrir a conversa individual; filtros (pendentes, descadastrados, sem WhatsApp, sem público, número suspeito, possível duplicado); exportação em CSV.
- **Importação CSV:** colunas `Nome` e `Telefone`, separadas por `;` ou `,`, em UTF-8 ou no formato do Excel. Os contatos entram no público escolhido, sem consentimento presumido.
- **Públicos:** criar, excluir e escolher quem faz parte.
- **Campanhas:** fila de envio com limite diário, para continuar em outro dia ou computador sem repetir mensagens. Mostra se cada campanha está completa ou incompleta.

### Telefones

- Sem `+`, o número é tratado como brasileiro: `(27) 99999-9999` vira `5527999999999`.
- Celular antigo sem o 9 recebe o 9 automaticamente.
- O mesmo número não pode ser cadastrado duas vezes: o sistema avisa em nome de quem ele já está e não salva.
- Número de outro país precisa começar com `+` e o código do país.

### `{nome}` nas mensagens

Vira o primeiro nome do cliente com inicial maiúscula. Se o cadastro tiver só um telefone no lugar do nome, `{nome}` é omitido: "Olá, {nome}!" vira "Olá!".

## Instalação

1. **Crie um projeto no Supabase.**
2. **Rode os SQL**, nesta ordem, no SQL Editor do Supabase:
   1. `supabase/schema.sql`: tabelas e regras de acesso.
   2. `supabase/002_descadastro_permanente.sql`: impede que um descadastrado volte a receber mensagens.
   3. `supabase/003_sem_whatsapp.sql`: marca "Sem WhatsApp".
3. **Configure o acesso:** em Authentication, desative o cadastro público de usuários e crie o usuário que vai usar o sistema.
4. **Preencha o `config.js`** com a URL do projeto e a chave publicável (Project Settings → API). Essa chave pode ficar no repositório; a chave secreta nunca.
5. **Publique** a pasta em qualquer hospedagem estática, como o GitHub Pages. O site precisa abrir em `https://`.

## Atualizações

A versão aparece no topo da página (por exemplo, `V1.8`) e sobe 0.1 a cada atualização. Depois de publicar, aperte **Ctrl + F5** no navegador para carregar a versão nova.

Quando uma atualização exigir mudança no banco, ela vem com um arquivo novo em `supabase/`, numerado em sequência. Rode-o no Supabase **antes** de publicar o `index.html`.
