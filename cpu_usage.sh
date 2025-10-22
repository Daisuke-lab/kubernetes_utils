#!/bin/bash

kubectl get pods --no-headers -o custom-columns="NAME:.metadata.name" | while read pod; do
  # Get current CPU usage in millicores
  usage=$(kubectl top pod "$pod" --no-headers 2>/dev/null | awk '{print $2}' | sed 's/m//')

  # Get CPU limit in millicores (convert cores to millicores if needed)
  limit=$(kubectl get pod "$pod" -o jsonpath="{.spec.containers[0].resources.limits.cpu}" | sed 's/m//')

  echo "$pod limit: $limit usage: $usage"

  # Compute percentage only if both values are numeric
  if [[ "$usage" =~ ^[0-9]+$ && "$limit" =~ ^[0-9]+$ && "$limit" -gt 0 ]]; then
    percent=$(echo "scale=1; $usage*100/$limit" | bc)

    # Highlight if usage > 80%
    if (( $(echo "$percent > 0" | bc -l) )); then
      echo "$pod: ${usage}m / ${limit}m (${percent}%)"
    fi
  fi
done
