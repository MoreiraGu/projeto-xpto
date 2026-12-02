<?php
// Intranet XPTO - lista e cadastra funcionarios no MariaDB
$servidor = getenv('SERVIDOR') ?: '?';
$cor      = getenv('COR') ?: '#333';
$msg = '';
$erro = '';

try {
    // Conexao com o banco (container "db", na rede backend)
    $pdo = new PDO(
        'mysql:host=' . getenv('DB_HOST') . ';dbname=' . getenv('DB_NAME') . ';charset=utf8mb4',
        getenv('DB_USER'),
        getenv('DB_PASSWORD'),
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );

    // Cadastro (formulario enviado por POST)
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $nome  = trim($_POST['nome'] ?? '');
        $setor = trim($_POST['setor'] ?? '');
        $ramal = trim($_POST['ramal'] ?? '');
        if ($nome === '' || $setor === '' || mb_strlen($nome) > 100 || mb_strlen($setor) > 50 || mb_strlen($ramal) > 10) {
            $erro = 'Preencha nome e setor (nome ate 100, setor ate 50, ramal ate 10 caracteres).';
        } else {
            // Prepared statement: evita SQL injection
            $st = $pdo->prepare('INSERT INTO funcionarios (nome, setor, ramal) VALUES (?, ?, ?)');
            $st->execute([$nome, $setor, $ramal]);
            // Post/Redirect/Get: redireciona para um GET, assim o F5 nao reenvia o formulario
            header('Location: ./?ok=' . urlencode($servidor), true, 303);
            exit;
        }
    }

    if (isset($_GET['ok'])) {
        $msg = 'Funcionario cadastrado pelo servidor ' . $_GET['ok'] . '.';
    }

    $lista = $pdo->query('SELECT id, nome, setor, ramal FROM funcionarios ORDER BY id')->fetchAll(PDO::FETCH_ASSOC);
} catch (PDOException $e) {
    $erro = 'Sem conexao com o banco de dados.';
    $lista = [];
}

function h($s) { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }
?>
<!doctype html>
<html lang="pt-br">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Intranet XPTO</title>
<style>
  body { margin: 0; font-family: system-ui, sans-serif; background: #f3f5f7; color: #15202b; }
  header { background: <?= h($cor) ?>; color: #fff; padding: 20px 16px; }
  header h1 { margin: 0; font-size: 1.6rem; }
  header p { margin: 4px 0 0; opacity: .9; }
  main { max-width: 820px; margin: 0 auto; padding: 20px 16px; display: grid; gap: 20px; }
  section { background: #fff; border: 1px solid #d9e0e7; border-radius: 10px; padding: 16px; }
  h2 { margin: 0 0 10px; font-size: 1.1rem; }
  table { width: 100%; border-collapse: collapse; }
  th, td { text-align: left; padding: 8px; border-bottom: 1px solid #e5e9ee; }
  th { font-size: .75rem; text-transform: uppercase; color: #5b6876; }
  form { display: flex; flex-wrap: wrap; gap: 8px; }
  input { flex: 1 1 160px; padding: 8px; border: 1px solid #c6cfd8; border-radius: 6px; font: inherit; }
  button { padding: 8px 16px; border: 0; border-radius: 6px; background: <?= h($cor) ?>; color: #fff; font: inherit; cursor: pointer; }
  .ok { color: #1f7a45; } .erro { color: #b4372f; }
  .tbl { overflow-x: auto; }
</style>
</head>
<body>
<header>
  <h1>Intranet XPTO</h1>
  <p>Atendido pelo SERVIDOR <?= h($servidor) ?> (web<?= h($servidor) ?>). Atualize a pagina para ver o balanceamento.</p>
</header>
<main>
  <section>
    <h2>Funcionarios (<?= count($lista) ?>)</h2>
    <?php if ($msg): ?><p class="ok"><?= h($msg) ?></p><?php endif; ?>
    <?php if ($erro): ?><p class="erro"><?= h($erro) ?></p><?php endif; ?>
    <div class="tbl">
    <table>
      <tr><th>ID</th><th>Nome</th><th>Setor</th><th>Ramal</th></tr>
      <?php foreach ($lista as $f): ?>
      <tr><td><?= h($f['id']) ?></td><td><?= h($f['nome']) ?></td><td><?= h($f['setor']) ?></td><td><?= h($f['ramal']) ?></td></tr>
      <?php endforeach; ?>
    </table>
    </div>
  </section>
  <section>
    <h2>Cadastrar funcionario</h2>
    <form method="post">
      <input name="nome" placeholder="Nome" maxlength="100" required>
      <input name="setor" placeholder="Setor" maxlength="50" required>
      <input name="ramal" placeholder="Ramal" maxlength="10">
      <button type="submit">Cadastrar</button>
    </form>
  </section>
</main>
</body>
</html>
