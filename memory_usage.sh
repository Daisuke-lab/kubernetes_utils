kubectl get pods --no-headers -o custom-columns="NAME:.metadata.name" | while read pod; do
  # Get current usage in Mi
  usage=$(kubectl top pod "$pod" --no-headers 2>/dev/null | awk '{print $3}' | sed 's/Mi//')
  # Get memory limit in Mi
  limit=$(kubectl get pod "$pod" -o jsonpath='{.spec.containers[0].resources.limits.memory}' | sed 's/Mi//;s/Gi/*1024/')
  # Compute percentage only if both values are numeric
  if [[ "$usage" =~ ^[0-9]+$ && "$limit" =~ ^[0-9]+$ && "$limit" -gt 0 ]]; then
    percent=$(echo "scale=1; $usage*100/$limit" | bc)
    if (( $(echo "$percent > 80" | bc -l) )); then
      echo "****$pod: ${usage}Mi / ${limit}Mi (${percent}%)****"
      #echo "$pod: ${usage}Mi / ${limit}Mi (${percent}%)"
    fi
  fi
done
