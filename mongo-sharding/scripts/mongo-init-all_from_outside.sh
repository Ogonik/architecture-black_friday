#!/bin/bash 

echo ""
echo ""
echo "____________Configuring configuration server replica set_________________"
docker compose exec -T configSrv mongosh --port 27020 <<EOF
config =  { 
            _id: "config_server", 
            members: [
              { _id : 0, host : "configSrv:27020" }
            ]
          };
rs.initiate(config)
EOF

echo ""
echo ""
echo "____________Configuring shard1 replica set_________________"
docker compose exec -T shard1 mongosh --port 27018 <<EOF
rs.initiate(
  {
    _id : "shard1",
    members: [
      { _id : 0, host : "shard1:27018" },
    ]
  }
);
EOF

echo ""
echo ""
echo "____________Configuring shard2 replica set_________________"
docker compose exec -T shard2 mongosh --port 27019 <<EOF
rs.initiate(
  {
    _id : "shard2",
    members: [
      { _id : 0, host : "shard2:27019" }
    ]
  }
);
EOF

echo ""
echo ""
echo "____________Configuring router replica set_________________"
docker compose exec -T mongos_router mongosh --port 27017 <<EOF

sh.addShard( "shard1/shard1:27018");
sh.addShard( "shard2/shard2:27019");

sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" } )

use somedb

for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"ly"+i})

db.helloDoc.countDocuments()

EOF

