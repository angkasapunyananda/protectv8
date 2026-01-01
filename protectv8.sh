#!/bin/bash

REMOTE_PATH="/var/www/pterodactyl/app/Http/Controllers/Api/Client/Servers/ServerController.php"
TIMESTAMP=$(date -u +"%Y-%m-%d-%H-%M-%S")
BACKUP_PATH="${REMOTE_PATH}.bak_${TIMESTAMP}"

echo "♻️ Proses Memasang proteksi Anti Akses Server User..."

if [ -f "$REMOTE_PATH" ]; then
  mv "$REMOTE_PATH" "$BACKUP_PATH"
  echo "ðŸ“¦ Backup file lama dibuat di $BACKUP_PATH"
fi

mkdir -p "$(dirname "$REMOTE_PATH")"
chmod 755 "$(dirname "$REMOTE_PATH")"

cat > "$REMOTE_PATH" << 'EOF'
<?php

namespace Pterodactyl\Http\Controllers\Api\Client\Servers;

use Illuminate\Support\Facades\Auth;
use Pterodactyl\Models\Server;
use Pterodactyl\Transformers\Api\Client\ServerTransformer;
use Pterodactyl\Services\Servers\GetUserPermissionsService;
use Pterodactyl\Http\Controllers\Api\Client\ClientApiController;
use Pterodactyl\Http\Requests\Api\Client\Servers\GetServerRequest;

class ServerController extends ClientApiController
{
    public function __construct(private GetUserPermissionsService $permissionsService)
    {
        parent::__construct();
    }

    public function index(GetServerRequest $request, Server $server): array
    {
        $authUser = Auth::user();

        if ($authUser->id !== 1 && (int) $server->owner_id !== (int) $authUser->id) {
            abort(403, '𝙰𝙽𝙶𝙺𝙰𝚂𝙰 𝙿𝚁𝙾𝚃𝙴𝙲𝚃 𝙰𝙽𝚃𝙸 𝙰𝙺𝚂𝙴𝚂 𝚂𝙴𝚁𝚅𝙴𝚁 𝙰𝙲𝚃𝙸𝚅𝙴. 𝙷𝙰𝙽𝚈𝙰 𝙱𝙸𝚂𝙰 𝙰𝙺𝚂𝙴𝚂 𝚂𝙴𝚁𝚅𝙴𝚁 𝙼𝙸𝙻𝙸𝙺 𝚂𝙴𝙽𝙳𝙸𝚁𝙸');
        }

        return $this->fractal->item($server)
            ->transformWith($this->getTransformer(ServerTransformer::class))
            ->addMeta([
                'is_server_owner' => $request->user()->id === $server->owner_id,
                'user_permissions' => $this->permissionsService->handle($server, $request->user()),
            ])
            ->toArray();
    }
}
EOF

chmod 644 "$REMOTE_PATH"

echo "Proteksi Anti Akses Server User berhasil dipasang!"
echo "Lokasi file: $REMOTE_PATH"
echo "Backup file lama: $BACKUP_PATH (jika sebelumnya ada)"
echo "Hanya Admin (ID 1) yang bisa Akses Server Controller."
