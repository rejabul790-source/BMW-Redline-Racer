using UnityEngine;

/// <summary>Starter Rigidbody controller. Assign four WheelColliders in Inspector.</summary>
[RequireComponent(typeof(Rigidbody))]
public sealed class BasicVehicleController : MonoBehaviour
{
    [Header("Wheel Colliders")]
    [SerializeField] private WheelCollider frontLeft, frontRight, rearLeft, rearRight;

    [Header("Handling")]
    [SerializeField, Min(0f)] private float motorTorque = 1500f;
    [SerializeField, Min(0f)] private float brakeTorque = 3000f;
    [SerializeField, Min(0f)] private float handbrakeTorque = 5000f;
    [SerializeField, Min(0f)] private float maxSteerAngle = 30f;
    [SerializeField, Min(1f)] private float maxSpeedKph = 180f;
    [SerializeField] private Vector3 centerOfMassOffset = new Vector3(0f, -0.35f, 0f);

    private Rigidbody body;
    private float throttleInput, steeringInput;
    private bool braking, handbraking;

    public float SpeedKph => body != null ? body.velocity.magnitude * 3.6f : 0f;

    private void Awake()
    {
        body = GetComponent<Rigidbody>();
        body.centerOfMass += centerOfMassOffset;
    }

    // Connect to Unity Input System or mobile touch controls.
    public void SetDriveInput(float throttle, float steering, bool brake, bool handbrake)
    {
        throttleInput = Mathf.Clamp(throttle, -1f, 1f);
        steeringInput = Mathf.Clamp(steering, -1f, 1f);
        braking = brake;
        handbraking = handbrake;
    }

    private void FixedUpdate()
    {
        if (frontLeft == null || frontRight == null || rearLeft == null || rearRight == null) return;

        float speedFactor = Mathf.Clamp01(1f - SpeedKph / maxSpeedKph);
        float torque = throttleInput * motorTorque * speedFactor;

        frontLeft.steerAngle = steeringInput * maxSteerAngle;
        frontRight.steerAngle = steeringInput * maxSteerAngle;
        rearLeft.motorTorque = torque;
        rearRight.motorTorque = torque;

        float serviceBrake = braking ? brakeTorque : 0f;
        frontLeft.brakeTorque = serviceBrake;
        frontRight.brakeTorque = serviceBrake;
        rearLeft.brakeTorque = serviceBrake + (handbraking ? handbrakeTorque : 0f);
        rearRight.brakeTorque = serviceBrake + (handbraking ? handbrakeTorque : 0f);
    }
}
