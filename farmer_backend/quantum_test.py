
import pennylane as qml

dev = qml.device("default.qubit", wires=2)

@qml.qnode(dev)
def quantum_test():
    qml.Hadamard(wires=0)
    qml.CNOT(wires=[0, 1])
    return qml.probs(wires=[0, 1])

print("Quantum simulation started!")
print("Quantum output:", quantum_test())
