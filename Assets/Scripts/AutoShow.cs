using UnityEngine;

public class AutoShow : MonoBehaviour
{
    // Start is called before the first frame update
    [Range(0.0f, 5.0f)]
    public float showSpeed = 2.0f;

    public Transform transform;
    
    void Start()
    {
        transform = this.GetComponent<Transform>();
    }

    // Update is called once per frame
    void Update()
    {
        float x = Input.GetAxis("Mouse X");
        
        transform.Rotate(Vector3.up, x * showSpeed);
    }
}
