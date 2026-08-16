# Server Consolidation Lab — Docker Version

This project follows the laboratory brief using **four isolated Docker containers**:

| Service | Container | Static IP | Host access |
|---|---|---:|---|
| Web | `lab-web` | `192.168.56.10` | http://localhost:8080 |
| Database | `lab-db` | `192.168.56.20` | private Docker network only |
| File/Samba | `lab-file` | `192.168.56.30` | SMB port 445 |
| Monitoring | `lab-monitoring` | `192.168.56.40` | http://localhost:19999 |

## 0. Before starting

Install Docker Desktop and make sure Docker is running.

Open PowerShell inside this project folder.

Check:

```powershell
docker --version
docker compose version
```

## 1. Put in your student information

Edit:

- `web/index.html`
- `db/init.sql`

Replace the placeholders with your real name, ID, program, and submission date.

## 2. Start the project

```powershell
docker compose up -d --build
```

Check:

```powershell
docker compose ps
```

You should see four services running.

## 3. Test the web service

Browser:

```text
http://localhost:8080
```

PowerShell:

```powershell
curl http://localhost:8080
```

## 4. Test the database

Run:

```powershell
docker exec -it lab-db mariadb -ulabuser -plabpass123 university_lab
```

Then inside MariaDB:

```sql
SHOW TABLES;
SELECT * FROM students;
EXIT;
```

The database is intentionally **not published to the host**, so it stays on the private Docker network.

## 5. Test service-to-service connectivity

Web -> Database port 3306:

```powershell
docker exec lab-web sh -c "nc -zv 192.168.56.20 3306"
```

Web -> File port 445:

```powershell
docker exec lab-web sh -c "nc -zv 192.168.56.30 445"
```

Web -> Monitoring port 19999:

```powershell
docker exec lab-web sh -c "nc -zv 192.168.56.40 19999"
```

These tests demonstrate permitted private-network connections.

## 6. Test the Samba file service

Username:

```text
labuser
```

Password:

```text
labpass123
```

On Windows File Explorer, try:

```text
\\localhost\labshare
```

If Docker Desktop/Windows does not allow SMB mapping through `localhost`, test the Samba service from another Linux container instead:

```powershell
docker run --rm --network server-consolidation-docker_labnet alpine sh -c "apk add --no-cache samba-client && smbclient //192.168.56.30/labshare -U labuser%labpass123 -c 'ls'"
```

Put at least three small text files inside the local `shared` folder. They will appear in the Samba share.

## 7. Monitoring

Open:

```text
http://localhost:19999
```

Also record basic Docker resource usage:

```powershell
docker stats
```

For evidence, capture CPU, memory, network I/O, and service status before/during/after your workload.

## 8. Generate a controlled workload

### Web workload

Run 100 requests:

```powershell
1..100 | ForEach-Object { curl.exe -s http://localhost:8080 > $null }
```

### Database workload

Run the same query repeatedly:

```powershell
1..100 | ForEach-Object {
  docker exec lab-db mariadb -ulabuser -plabpass123 university_lab -e "SELECT * FROM students;" > $null
}
```

### File workload

Create test files:

```powershell
1..100 | ForEach-Object {
  "Server consolidation test $_" | Out-File -Encoding utf8 ".\shared\test-$_.txt"
}
```

After measuring, delete temporary workload files if needed.

## 9. Evidence commands

Save these outputs/screenshots for the report:

```powershell
docker compose ps
docker network inspect server-consolidation-docker_labnet
docker stats --no-stream
docker logs lab-web --tail 20
docker logs lab-db --tail 20
docker logs lab-file --tail 20
docker logs lab-monitoring --tail 20
```

Also capture:

- Web page in browser
- MariaDB `SELECT * FROM students`
- Samba share containing at least three files
- Netdata dashboard
- Workload results
- Before/after resource measurements

## 10. Stop or reset

Stop:

```powershell
docker compose down
```

Stop and remove database/monitoring volumes:

```powershell
docker compose down -v
```

## Important

The lab brief says the experiment must target **only your own laboratory system**. Do not point the workload commands at public websites, university infrastructure, or any third-party system.

If Docker reports that subnet `192.168.56.0/24` overlaps with another network, change the subnet and the four static IP addresses together, for example to `172.28.0.0/24`.
