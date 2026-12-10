aws eks update-kubeconfig --name tetragon-audit-test --region ap-south-1
kubectl create ns argocd
cd C:\Users\pce66\Desktop\test-folder\tools\argocd
helm install argocd . -n argocd
kubectl port-forward -n argocd svc/argocd-server 8080:443
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}"

cd C:\Users\pce66\Desktop\test-folder\bootstrap
kubectl apply -f app/application.yaml
kubectl apply -f fluentbit/appproject.yaml
kubectl apply -f fluentbit/application.yaml
kubectl apply -f tetragon/application.yaml