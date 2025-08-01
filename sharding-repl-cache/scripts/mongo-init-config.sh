#!/bin/bash

mongosh <<EOF
echo "Configuring configuration server replica set"
config =  { 
            _id: "config_server", 
            members: [
              { _id : 0, host : "configSrv:27017" }
            ]
          };
rs.initiate(config)
EOF

#rs.initiate({_id : "config_server", configsvr: true, members: [{ _id : 0, host : "configSrv:27017" }]});

#config = { _id: "csReplSet", members:[
#          { _id : 0, host : "localhost:57040" },
#          { _id : 1, host : "localhost:57041" },
#          { _id : 2, host : "localhost:57042" }]};
#rs.initiate(config)

