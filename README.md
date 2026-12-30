# AUTO CARS — Oficina Mecânica

Aplicação React + Vite para gestão de oficina mecânica.

## Executar localmente

```bash
npm install
npm run dev
```

Abra o endereço indicado pelo Vite (normalmente http://localhost:5173).

## Primeiro acesso local

- Usuário: `admin`
- Senha inicial: `AutoCars@2026`

Altere a senha na página **Equipe e acessos** depois de entrar.

## Contas e perfis

O administrador pode abrir **Equipe e acessos > Adicionar funcionário**, criar nome de usuário e senha, e escolher o perfil. Os perfis disponíveis são Administrador, Gerente, Recepcionista, Mecânico, Financeiro, Estoquista e Cliente.

Para criar uma conta de Cliente, primeiro cadastre a pessoa em **Clientes**. Depois crie a conta com perfil **Cliente** e vincule-a ao cadastro correspondente. Ao entrar, ela verá somente o portal local com seus veículos, ordens e agendamentos vinculados.

As páginas exibidas dependem do perfil:

- Administrador e Gerente: todos os módulos.
- Recepcionista: visão geral, clientes, veículos, ordens e agenda.
- Mecânico: veículos, ordens atribuídas ao próprio mecânico e serviços.
- Financeiro: financeiro e relatórios.
- Estoquista: estoque e serviços.
- Cliente: portal de acompanhamento.

## Importante — estado atual

Esta entrega usa `localStorage` para armazenar dados e contas neste navegador. Portanto, contas e dados não são compartilhados entre computadores ou navegadores. As regras de perfil nesta versão controlam a interface do cliente, mas não substituem autorização no servidor. Não utilize esta autenticação local para dados reais/sensíveis em produção.

Para operação comercial multiusuário, configure Supabase Auth, tabelas PostgreSQL e políticas RLS no Supabase. As variáveis necessárias estão em `.env.example`.


## Novos recursos
- Check-in e check-out do mecânico por ordem de serviço.
- Solicitações de peças vinculadas às OS e acompanhamento pelo estoque.
- Biblioteca de arquivos com envio de arquivos individuais, pastas e ZIP.
- Organização por palavras-chave: Dianteiro, Traseiro, Peça, Vitrine, Laudo e O.S.
- Agendamentos exibidos no padrão brasileiro (dd/mm/aaaa).
- Aviso interno no portal do cliente quando a OS muda para "Pronto para retirada".
- Atalho para abrir mensagem pronta no WhatsApp do cliente.

### Limitações importantes
Os arquivos ficam no IndexedDB deste navegador. Para compartilhá-los entre computadores, será necessário integrar Supabase Storage. O aviso interno aparece no portal e no sistema; o envio automático de WhatsApp exige uma integração oficial (WhatsApp Business Cloud API ou provedor), com credenciais da oficina. O botão abre a mensagem pronta, mas não a envia sozinho.
