# дз4

Я поднял виртуалку с Ubuntu в Yandex Cloud. Сеть, подсеть, виртуалку и правила для SSH сделал через Terraform.

[Отчёт со скринами](REPORT.md)

## Как запустить

У меня уже были установлены Terraform и Yandex Cloud CLI. В `yc` я заранее выбрал облако и каталог.

Все команды ниже запускаются из папки с файлами `.tf`. Если ключа `cloud-hw4` ещё нет, его можно создать так

```bash
ssh-keygen -t ed25519 -f ~/.ssh/cloud-hw4
```

Сначала передаю Terraform данные для входа в облако, путь к открытому ключу и свой внешний IP. По SSH можно зайти только с этого IP.

```bash
export YC_CLOUD_ID="$(yc config get cloud-id)"
export YC_FOLDER_ID="$(yc config get folder-id)"
export YC_TOKEN="$(yc iam create-token)"
export TF_VAR_public_key_path="$HOME/.ssh/cloud-hw4.pub"
export TF_VAR_ssh_ip="$(curl -4fsS https://api.ipify.org)"
```

Дальше запускаю Terraform. Первая команда скачивает провайдер, вторая показывает, что будет создано, а третья создаёт всё после подтверждения.

```bash
terraform init
terraform plan
terraform apply
```

Внешний IP виртуалки беру из вывода Terraform, чтобы не копировать его руками.

```bash
ssh -i ~/.ssh/cloud-hw4 ubuntu@"$(terraform output -raw vm_public_ip)"
```

Уже на виртуалке проверяю имя и IP, потом выхожу.

```bash
hostname
ip -brief address
exit
```

## Что у меня пошло не так

С VPN у меня постоянно менялся IP, и SSH зависал. В итоге я оставил VPN включённым, а для SSH выбрал Wi-Fi. На моём Mac он называется `en0`.

Перед `terraform plan` и `terraform apply` для такого подключения нужно взять IP именно через Wi-Fi.

```bash
export TF_VAR_ssh_ip="$(curl --interface en0 -4fsS https://api.ipify.org)"
```

А подключался я через тот же интерфейс.

```bash
ssh -o 'ProxyCommand=/usr/bin/nc -b en0 %h %p' -i ~/.ssh/cloud-hw4 ubuntu@"$(terraform output -raw vm_public_ip)"
```

## Как всё удалить

Чтобы дальше не тратить грант, после проверки можно удалить ресурсы. Команду нужно запускать из той же папки, где делали `apply`. Там Terraform хранит файл `terraform.tfstate` со списком созданных ресурсов.

```bash
terraform destroy
unset YC_TOKEN
```
