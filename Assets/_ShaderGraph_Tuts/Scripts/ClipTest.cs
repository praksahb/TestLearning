using UnityEngine;

public class ClipTest : MonoBehaviour
{
    private void Start()
    {
        Camera cam = Camera.main;
        Matrix4x4 VP = cam.projectionMatrix * cam.worldToCameraMatrix;
        Vector4 worldPos = new Vector4(transform.position.x, transform.position.y, transform.position.z, 1);
        Vector4 clip = VP * worldPos;

        float zOverW = clip.z / clip.w;

        Debug.Log($"{name}: W = {clip.w:F3}, Z/W = {zOverW:F3}");
    }
}
