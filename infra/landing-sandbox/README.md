# Sandbox de la landing Startería

[Abrir la landing pública V4.2](https://ds737k4saeu6t.cloudfront.net/). La cuenta AWS del sandbox es `634845602060` y los buckets están en Ohio (`us-east-2`).

## Trabajar en equipo

Cada persona que administre el sandbox usa su propio perfil de AWS CLI con permisos para los recursos y el bucket de estado. Compartan esta carpeta y `.terraform.lock.hcl` mediante su repositorio. Para los visitantes, basta con el enlace público.

Desde esta carpeta, en una sesión autenticada de PowerShell, seleccionen el perfil de AWS de cada persona y revisen el plan.

```powershell
$env:AWS_PROFILE = 'starteria-sandbox'
aws sts get-caller-identity --query Account --output text
terraform init
terraform plan '-out=landing.tfplan'
```

Quien vaya a aplicar el plan debe revisar su alcance primero y mantener el archivo de plan en su equipo. Ejecuten `terraform apply landing.tfplan` solo para un plan revisado. Si trabajan desde otros equipos, ejecuten el plan con sus propias credenciales.

El backend guarda el estado compartido en `s3://starteria-landing-tfstate-634845602060/landing-sandbox/terraform.tfstate`. El bucket tiene acceso público bloqueado, cifrado SSE-S3 y versionado. El bloqueo nativo de S3 evita que dos operaciones de Terraform escriban el estado al mismo tiempo.

## Actualizar el HTML de revisión

Terraform administra la infraestructura. El HTML se publica como `index.html` en el bucket privado de la landing. Ejecuten este comando desde la raíz de `plataforma-starteria` con el perfil del sandbox.

```powershell
aws s3api put-object `
  --bucket starteria-landing-sandbox-634845602060 `
  --expected-bucket-owner 634845602060 `
  --key index.html `
  --body docs/design-references/landing-v4-2/Starteria_Landing_V4_2_Secciones.html `
  --content-type 'text/html; charset=utf-8' `
  --cache-control 'public,max-age=60,s-maxage=300' `
  --checksum-algorithm SHA256 `
  --region us-east-2
```

CloudFront puede tardar hasta cinco minutos en servir una actualización según la caché. Comprueben que la URL pública carga la versión esperada.

## Estimación de AWS

Con 1 GB transferido y 10.000 solicitudes HTTPS al mes, CloudFront y S3 suman aproximadamente US$0,10 al mes a tarifa pública. Al aplicar la capa gratuita de CloudFront, S3 queda por debajo de US$0,01 al mes en el escenario de 100 escrituras y 10.000 lecturas. El estado de Terraform añade almacenamiento y solicitudes de S3 de bajo volumen. [Calculadora de AWS](https://calculator.aws/) · [Capa gratuita de CloudFront](https://aws.amazon.com/cloudfront/faqs/) · [Precios de S3](https://aws.amazon.com/s3/pricing/)
