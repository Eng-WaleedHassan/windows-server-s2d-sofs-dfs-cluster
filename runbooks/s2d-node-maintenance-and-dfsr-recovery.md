# S2D Safe Node Maintenance & DFS-R Recovery SOP

## Safe S2D Node Patching Sequence
1. Verify `Get-VirtualDisk` shows **Healthy** and zero active `Get-StorageJob` repairs before starting.
2. Pause and drain the target node: `Suspend-ClusterNode -Name S2D-NODE01 -Drain`.
3. Enable storage maintenance mode: `Get-StorageScaleUnit -FriendlyName S2D-NODE01 | Enable-StorageMaintenanceMode`.
4. Patch and reboot the node, then exit maintenance mode (`Disable-StorageMaintenanceMode`) and resume (`Resume-ClusterNode -Failback NoFailback`).
5. Wait until all `StorageJob` resyncs reach 100% Healthy before moving to the next node.
