
import pennylane as qml
from pennylane import numpy as np

N_QUBITS = 4
N_CLASSES = 4

dev = qml.device("default.qubit", wires=N_QUBITS)

@qml.qnode(dev)
def quantum_circuit(inputs, weights):
    for i in range(N_QUBITS):
        qml.RY(inputs[i], wires=i)
        qml.RZ(inputs[i], wires=i)

    for i in range(N_QUBITS - 1):
        qml.CNOT(wires=[i, i + 1])

    for layer in range(2):
        for i in range(N_QUBITS):
            qml.RY(weights[layer, i], wires=i)
            qml.RZ(weights[layer, i], wires=i)

        for i in range(N_QUBITS - 1):
            qml.CNOT(wires=[i, i + 1])

    return [qml.expval(qml.PauliZ(i)) for i in range(N_QUBITS)]

def quantum_features(image_features):
    features = np.array(image_features, requires_grad=False)
    features = np.tanh(features) * np.pi

    weights = np.zeros((2, N_QUBITS), requires_grad=False)

    return quantum_circuit(features, weights)

if __name__ == "__main__":
    sample = [0.2, 0.5, 0.7, 0.9]
    print("Quantum output:", quantum_features(sample))