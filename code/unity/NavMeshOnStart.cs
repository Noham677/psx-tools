using System.Collections.Generic;
using UnityEngine;
using UnityEngine.AI;

/// <summary>
/// Builds the NavMesh from the colliders under this object when the scene starts. No package and no baked file.
/// Good for small or generated levels. For a big one, bake it in the editor and remove this script.
/// </summary>
[DefaultExecutionOrder(-100)]
public class NavMeshOnStart : MonoBehaviour
{
    [Tooltip("Room to keep between the walls and the people, in metres.")]
    public float radius = 0.4f;
    public float height = 1.8f;

    private NavMeshDataInstance instance;

    private void OnEnable()
    {
        var sources = new List<NavMeshBuildSource>();
        NavMeshBuilder.CollectSources(transform, ~0, NavMeshCollectGeometry.PhysicsColliders, 0, new List<NavMeshBuildMarkup>(), sources);
        var bounds = new Bounds(transform.position, Vector3.one);
        foreach (var c in GetComponentsInChildren<Collider>()) bounds.Encapsulate(c.bounds);
        bounds.Expand(2f);

        NavMeshBuildSettings settings = NavMesh.GetSettingsByID(0);      // 0 is the "Humanoid" agent type
        settings.agentRadius = radius;
        settings.agentHeight = height;
        settings.agentClimb = 0.2f;
        NavMeshData data = NavMeshBuilder.BuildNavMeshData(settings, sources, new Bounds(bounds.center - transform.position, bounds.size), transform.position, Quaternion.identity);
        instance = NavMesh.AddNavMeshData(data, transform.position, Quaternion.identity);
    }

    private void OnDisable() { instance.Remove(); }
}
