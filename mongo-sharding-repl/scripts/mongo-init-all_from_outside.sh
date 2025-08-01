#!/bin/bash 

echo ""
echo ""
echo "____________Configuring configuration server replica set _________________"
docker compose exec -T configSrv-1 mongosh --port 27020 <<EOF
config =  { 
            _id: "config_server", 
            members: [
              { _id : 0, host : "configSrv-1:27020" },
              { _id : 1, host : "configSrv-2:27120" },
              { _id : 2, host : "configSrv-3:27220" },
            ]
          };
rs.initiate(config)
EOF

echo ""
echo ""
echo "____________Configuring shard1-1 in replica set shard1_________________"
docker compose exec -T shard1-1 mongosh --port 27018 <<EOF
rs.initiate(
  {
    _id : "shard1",
    members: [
      { _id : 0, host : "shard1-1:27018" },
      { _id : 1, host : "shard1-2:27118" },
      { _id : 2, host : "shard1-3:27218" },
    ]
  }
);
EOF


echo ""
echo ""
echo "____________Configuring shard2-1 in replica set shard2_________________"
docker compose exec -T shard2-1 mongosh --port 27019 <<EOF
rs.initiate(
  {
    _id : "shard2",
    members: [
      { _id : 0, host : "shard2-1:27019" },
      { _id : 1, host : "shard2-2:27119" },
      { _id : 2, host : "shard2-3:27219" },
    ]
  }
);
EOF


echo ""
echo ""
echo "____________Configuring router replica set_________________"
docker compose exec -T mongos_router-1 mongosh --port 27017 <<EOF

sh.addShard( "shard1/shard1-1:27018,shard1-2:27118,shard1-3:27218");
sh.addShard( "shard2/shard2-1:27019,shard2-2:27119,shard2-3:27219");

sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" } )

use somedb

for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"ly"+i})

db.helloDoc.countDocuments()

EOF

