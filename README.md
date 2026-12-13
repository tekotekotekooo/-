# Запуск hw4 в Yandex Cloud

Проверено с Terraform 1.12.2 и провайдером Yandex 0.260.0. Нужны настроенный профиль `yc` с облаком и каталогом, доступ к провайдеру Terraform и ключ SSH. Для нового ключа можно выполнить `ssh-keygen -t ed25519 -f ~/.ssh/cloud-hw4`, если такого файла ещё нет.

Запускайте из распакованного каталога для нового стенда. Архив не содержит состояния существующих ресурсов. Создание ВМ, диска и публичного IP расходует средства.

```bash
export YC_CLOUD_ID="$(yc config get cloud-id)"
export YC_FOLDER_ID="$(yc config get folder-id)"
export YC_TOKEN="$(yc iam create-token)"
export TF_VAR_public_key_path="$HOME/.ssh/cloud-hw4.pub"
export TF_VAR_ssh_ip="$(curl -4fsS https://api.ipify.org)"
terraform init
terraform plan
terraform apply
```

Проверьте план перед подтверждением. Вход на порт 22 разрешён с одного IPv4. Адрес должен соответствовать маршруту SSH. При смене адреса обновите переменную и повторите plan и apply.

```bash
ssh -i ~/.ssh/cloud-hw4 ubuntu@"$(terraform output -raw vm_public_ip)"
hostname
ip -brief address
exit
```

На моём Mac с VPN для SSH использовался Wi-Fi en0. В этом случае до plan и apply адрес задаётся командой `export TF_VAR_ssh_ip="$(curl --interface en0 -4fsS https://api.ipify.org)"`. Для подключения через этот же интерфейс на macOS подходит команда

```bash
ssh -o 'ProxyCommand=/usr/bin/nc -b en0 %h %p' -i ~/.ssh/cloud-hw4 ubuntu@"$(terraform output -raw vm_public_ip)"
```

После проверки в том же каталоге с сохранённым состоянием и переменными окружения выполните

```bash
terraform destroy
unset YC_TOKEN
```

Перед подтверждением проверьте список ресурсов. Если IAM-токен истёк, заново выполните команду получения токена.
