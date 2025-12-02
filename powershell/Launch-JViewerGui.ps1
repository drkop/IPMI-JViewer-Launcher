Add-Type -AssemblyName System.Windows.Forms
$form = New-Object System.Windows.Forms.Form
$form.Text = "IPMI JViewer Launcher"
$form.Size = New-Object Drawing.Size(300,200)

$ipBox = New-Object System.Windows.Forms.TextBox
$ipBox.Top = 20; $ipBox.Left = 20; $ipBox.Width = 240
$ipBox.PlaceholderText = "IP адрес"

$userBox = New-Object System.Windows.Forms.TextBox
$userBox.Top = 50; $userBox.Left = 20; $userBox.Width = 240
$userBox.PlaceholderText = "Имя пользователя"

$passBox = New-Object System.Windows.Forms.TextBox
$passBox.Top = 80; $passBox.Left = 20; $passBox.Width = 240
$passBox.UseSystemPasswordChar = $true
$passBox.PlaceholderText = "Пароль"

$startButton = New-Object System.Windows.Forms.Button
$startButton.Text = "Запустить"
$startButton.Top = 120; $startButton.Left = 20; $startButton.Width = 240
$startButton.Add_Click({
    Import-Module JViewerTools
    Start-JViewer -Ip $ipBox.Text -Username $userBox.Text -Password $passBox.Text
    $form.Close()
})

$form.Controls.AddRange(@($ipBox,$userBox,$passBox,$startButton))
$form.ShowDialog()
