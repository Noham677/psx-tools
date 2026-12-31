using UnityEngine;
using UnityEngine.AI;

/// <summary>
/// Walks to a random place on the NavMesh, stops for a while, and goes on.
/// Needs an Animator whose states have the names of the clips: walk, idle, look_around...
/// </summary>
[RequireComponent(typeof(NavMeshAgent), typeof(Animator))]
public class WanderingNpc : MonoBehaviour
{
    [Tooltip("Width and depth of its area in metres, around the place where it starts.")]
    public Vector2 area = new Vector2(16f, 8f);
    [Tooltip("Ground speed of the walk clip, in metres per second.")]
    public float walkSpeed = 0.95f;
    [Tooltip("Shortest and longest stop, in seconds.")]
    public Vector2 stop = new Vector2(2f, 7f);
    [Tooltip("One of these plays at each stop.")]
    public string[] stopClips = { "idle", "look_around", "arms_crossed" };

    private NavMeshAgent agent;
    private Animator animator;
    private NavMeshPath path;
    private Vector3 home;
    private Transform friend;       // someone to look at while it stands still
    private float wait, stuck;
    private bool walking;

    private void Start()
    {
        agent = GetComponent<NavMeshAgent>();
        animator = GetComponent<Animator>();
        path = new NavMeshPath();
        home = transform.position;
        agent.enabled = true;                 // off in the prefab: the NavMesh may be built when the scene starts
        agent.speed = walkSpeed;
        Stay();
        wait = Random.Range(0.1f, 3f);        // they don't all leave at once
    }

    private void Update()
    {
        if (!walking)
        {
            if (friend != null) Turn(friend.position - transform.position);
            wait -= Time.deltaTime;
            if (wait <= 0f) Go();
            return;
        }
        float speed = agent.velocity.magnitude;
        animator.speed = Mathf.Clamp(speed / walkSpeed, 0.3f, 1.3f);      // slower steps when the agent slows down: the feet don't slide
        stuck = speed < walkSpeed * 0.2f ? stuck + Time.deltaTime : 0f;
        if (!agent.pathPending && agent.remainingDistance < 0.3f || stuck > 1.5f) Stay();
    }

    private void Go()
    {
        friend = null;
        for (int i = 0; i < 10; i++)
        {
            Vector3 p = home + new Vector3(Random.Range(-0.5f, 0.5f) * area.x, 0f, Random.Range(-0.5f, 0.5f) * area.y);
            if (!NavMesh.SamplePosition(p, out NavMeshHit hit, 1f, NavMesh.AllAreas)) continue;                  // inside a house
            if (!agent.CalculatePath(hit.position, path) || path.status != NavMeshPathStatus.PathComplete) continue;   // on a roof, behind a fence
            agent.SetPath(path);
            stuck = 0f;
            walking = true;
            animator.CrossFadeInFixedTime("walk", 0.2f);
            return;
        }
        Stay();
    }

    private void Stay()
    {
        walking = false;
        if (agent.isOnNavMesh) agent.ResetPath();
        wait = Random.Range(stop.x, stop.y);
        animator.speed = 1f;
        animator.CrossFadeInFixedTime(stopClips[Random.Range(0, stopClips.Length)], 0.2f);
    }

    /// <summary>Stops, turns to someone and plays a clip: npc.Greet(player.transform, "talk", 4f)</summary>
    public void Greet(Transform who, string clip = "wave", float seconds = 2f)
    {
        Stay();
        friend = who;
        wait = seconds;
        animator.CrossFadeInFixedTime(clip, 0.2f);
    }

    private void Turn(Vector3 way)
    {
        way.y = 0f;
        if (way.sqrMagnitude < 0.01f) return;
        transform.rotation = Quaternion.RotateTowards(transform.rotation, Quaternion.LookRotation(way), 230f * Time.deltaTime);
    }
}
