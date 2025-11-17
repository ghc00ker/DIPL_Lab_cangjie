package cjcj.executor

import cjcj.visitor.*
import cjcj.scanner.TokenKind
import cjcj.scanner.Token
import std.convert.*

class Lab1TodoException <: Exception {
    public init(message: String) {
        super("Lab 1 TODO: " + message)
    }
}

/** 
 * Evaluator Visitor
 *
 * Lab1 TODO: We have given the simplest form, each `Node` will return a `Value` after evaluation.
 * But is this sufficient? Do you need to add something new to handle ASTs that don't return a value?
 *
 * You may need to modify the member variables and/or generic parameters of the Evaluator class.
 */
class BreakException <: Exception {
    public init() {
        super("break")
    }
}

class ContinueException <: Exception {
    public init() {
        super("continue")
    }
}
public open class Evaluator <: Visitor<Value> {
    // How do you get and set the context when executing an expression?
    // You might need to add some member variables to do this.
    //
    // private let context = ...
    private var scope_ = Environment<String, (TokenKind, TokenKind, ?Value)>() // keyword, type, value
    private var whileDepth = 0
    public open override func visit(_: Program): Value {
        // println("enter program")
        throw UnsupportedException("Unimplemented method for Visitor : Program")
    }

    // This is just an example of how to implement the visit method for BinaryExpr.
    // You may need to modify, split, or completely rewrite it depending on your design.
    public open override func visit(expr: BinaryExpr): Value {
        // println("enter binary")
        let left = expr.left.traverse(this)
        let right = expr.right.traverse(this)
        try {
            match (expr.oper.kind) {
                case TokenKind.ADD => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) => Value.from(a + b)
                    case (VString(a), VString(b)) => Value.from(a + b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.ADD_TYPE_MISMATCH,
                        "cannot add left = ${left}, right = ${right}", expr)
                }
                case TokenKind.SUB => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) => Value.from(a - b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.SUB_TYPE_MISMATCH,
                        "cannot sub left = ${left}, right = ${right}", expr)
                }
                case TokenKind.MUL => match ((left, right)) {
                    // 匹配模式获取ab
                    case (VInteger(a), VInteger(b)) => Value.from(a * b)
                    case (VInteger(a), VString(b)) => Value.from(b * a)
                    case (VString(b), VInteger(a)) => Value.from(b * a)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.MUL_TYPE_MISMATCH,
                        "cannot mul left = ${left}, right = ${right}", expr)
                }
                case TokenKind.DIV => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) where b == 0 => throw CjcjRuntimeErrorWithLocation(ErrorCode.DIV_BY_ZERO,
                        "division by zero", expr)
                    case (VInteger(a), VInteger(b)) => Value.from(a / b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.DIV_TYPE_MISMATCH,
                        "cannot div left = ${left}, right = ${right}", expr)
                }
                case TokenKind.MOD => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) where b == 0 => throw CjcjRuntimeErrorWithLocation(ErrorCode.MOD_BY_ZERO,
                        "modulo by zero", expr)
                    case (VInteger(a), VInteger(b)) => Value.from(a % b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.MOD_TYPE_MISMATCH,
                        "cannot mod left = ${left}, right = ${right}", expr)
                }
                case TokenKind.EXP => match ((left, right)) {
                    // where 判定
                    case (VInteger(a), VInteger(b)) where b >= 0 => Value.from(a ** UInt64(b))
                    case (VInteger(a), VInteger(b)) => throw CjcjRuntimeErrorWithLocation(ErrorCode.EXP_NEGATIVE_POWER,
                        "b < 0", expr)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.EXP_TYPE_MISMATCH,
                        "cannot exp left = ${left}, right = ${right}", expr)
                }
                case TokenKind.LT => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) => Value.from(a < b)
                    case (VString(a), VString(b)) => Value.from(a < b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.CMP_TYPE_MISMATCH,
                        "cannot lt left = ${left}, right = ${right}", expr)
                }
                case TokenKind.LE => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) => Value.from(a <= b)
                    case (VString(a), VString(b)) => Value.from(a <= b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.CMP_TYPE_MISMATCH,
                        "cannot le left = ${left}, right = ${right}", expr)
                }
                case TokenKind.GT => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) => Value.from(a > b)
                    case (VString(a), VString(b)) => Value.from(a > b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.CMP_TYPE_MISMATCH,
                        "cannot gt left = ${left}, right = ${right}", expr)
                }
                case TokenKind.GE => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) => Value.from(a >= b)
                    case (VString(a), VString(b)) => Value.from(a >= b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.CMP_TYPE_MISMATCH,
                        "cannot ge left = ${left}, right = ${right}", expr)
                }
                case TokenKind.EQUAL => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) => Value.from(a == b)
                    case (VString(a), VString(b)) => Value.from(a == b)
                    case (VBoolean(a), VBoolean(b)) => Value.from(a == b)
                    case (VUnit, VUnit) => Value.from(true)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.EQ_TYPE_MISMATCH,
                        "cannot eq left = ${left}, right = ${right}", expr)
                }
                case TokenKind.NOTEQ => match ((left, right)) {
                    case (VInteger(a), VInteger(b)) => Value.from(a != b)
                    case (VString(a), VString(b)) => Value.from(a != b)
                    case (VBoolean(a), VBoolean(b)) => Value.from(a != b)
                    case (VUnit, VUnit) => Value.from(false)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.NEQ_TYPE_MISMATCH,
                        "cannot neq left = ${left}, right = ${right}", expr)
                }
                case TokenKind.AND => match ((left, right)) {
                    case (VBoolean(a), _) where a == false => Value.from(false)
                    case (VBoolean(a), VBoolean(b)) => Value.from(a && b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.AND_TYPE_MISMATCH,
                        "cannot and left = ${left}, right = ${right}", expr)
                }
                case TokenKind.OR => match ((left, right)) {
                    case (VBoolean(a), _) where a == true => Value.from(true)
                    case (VBoolean(a), VBoolean(b)) => Value.from(a || b)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.OR_TYPE_MISMATCH,
                        "cannot or left = ${left}, right = ${right}", expr)
                }
                case _ => throw Lab1TodoException("Unimplemented Binary Operator `${expr.oper.kind}`")
            }
        } catch (e: OverflowException) {
            match (e.message) {
                case "add" => throw CjcjRuntimeErrorWithLocation(ErrorCode.ADD_OVERFLOW,
                    "overflow add: left = ${left}, right = ${right}", expr)
                case "sub" => throw CjcjRuntimeErrorWithLocation(ErrorCode.SUB_OVERFLOW,
                    "overflow sub: left = ${left}, right = ${right}", expr)
                case "mul" => throw CjcjRuntimeErrorWithLocation(ErrorCode.MUL_OVERFLOW,
                    "overflow mul: left = ${left}, right = ${right}", expr)
                case "pow" => throw CjcjRuntimeErrorWithLocation(ErrorCode.EXP_OVERFLOW,
                    "overflow exp: left = ${left}, right = ${right}", expr)
                case _ => throw Lab1TodoException("You need to handle overflow of ${e.message}")
            }
        }
    }

    public open override func visit(expr: UnaryExpr): Value {
        // println("enter unary")
        let right = expr.right.traverse(this)
        try {
            match (expr.oper.kind){
                case TokenKind.SUB => match (right){
                    case VInteger(a) => Value.from(-a)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.NEG_TYPE_MISMATCH,
                        "cannot neg right = ${right}", expr)
                }
                case TokenKind.NOT => match(right){
                    case VBoolean(a) => Value.from(!a)
                    case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.NOT_TYPE_MISMATCH,
                        "cannot not right = ${right}", expr)
                }
                case _ => throw Lab1TodoException("Unimplemented Unary Operator `${expr.oper.kind}`")
            }
        } catch (e: OverflowException) {
            match (e.message) {
                case "neg" => throw CjcjRuntimeErrorWithLocation(ErrorCode.NEG_OVERFLOW,
                    "overflow neg: right = ${right}", expr)
                case _ => throw Lab1TodoException("You need to handle overflow of ${e.message}")
            }
        }
    }

    public open override func visit(par: ParenExpr): Value {
        // println("enter paren")
        let expr = par.parenthesizedExpr
        return expr.traverse(this)
    }

    public open override func visit(lit: LitConstExpr): Value {
        // println("enter litconst")
        match (lit.literal.kind) {
            case TokenKind.INTEGER_LITERAL => Value.from(Int64.parse(lit.literal.value))
            case TokenKind.BOOL_LITERAL => Value.from(Bool.parse(lit.literal.value))
            case TokenKind.STRING_LITERAL => Value.from(lit.literal.value)
            case TokenKind.UNIT_LITERAL => Value.VUnit
            // bug1: unit -> unit_literal
            case _ => throw Lab1TodoException("There are more literal types to implement: ${lit.literal.kind}")
        }
    }

    public open override func visit(expr: AssignExpr): Value {
        // println("visit assign")
        let nameLeft: String
        let valueRight: Value
        match (expr.left){
            case refExpr: RefExpr => 
                nameLeft = refExpr.identifier.value
            case _ => throw Lab1TodoException("assign expr's left is not a refexpr")
        }
        let right = expr.right.traverse(this)
        if (let Some(leftValue) <- scope_.getGlobal(nameLeft)){
            if (leftValue[0] == TokenKind.LET && leftValue[2].isNone()){
                throw CjcjRuntimeErrorWithLocation(ErrorCode.ASSGIN_IMMUT_VAR, "assign left ${nameLeft} is immutable", expr)
            } else {
                // match (expr.right){
                //     case litConstExpr: LitConstExpr => va
                //     case refExpr: RefExpr =>
                //     case _ => throw Lab1TodoException("right value of assignexpr not implemented")
                // }
                valueRight = expr.right.traverse(this)
                let newValue: (TokenKind, TokenKind, ?Value)
                var newValueInline: ?Value = None
                match (valueRight){
                    case VInteger(a) where leftValue[1] == TokenKind.INT64 => newValueInline = Value.from(a)
                    case VString(a) where leftValue[1] == TokenKind.STRING_LITERAL => newValueInline = Value.from(a)
                    case VBoolean(a) where leftValue[1] == TokenKind.BOOLEAN => newValueInline = Value.from(a)
                    case VUnit where leftValue[1] == TokenKind.UNIT => newValueInline = VUnit
                    case _ => CjcjRuntimeErrorWithLocation(ErrorCode.ASSIGN_TYPE_MISMATCH, "assign left ${nameLeft} not match right ${right}", expr)
                }
                newValue = (leftValue[0], leftValue[1], newValueInline)
                scope_.set(nameLeft, newValue)
                // println("${nameLeft} = ${newValue[2]}")
                return VUnit
            }
        } else {
            throw CjcjRuntimeErrorWithLocation(ErrorCode.UNDEFINED_VAR, "assign left ${nameLeft} is not defined", expr)
        }
    }

    public open override func visit(ref: RefExpr): Value {
        // println("visit ref")
        let name = ref.identifier.value
        let ret: (TokenKind, TokenKind, ?Value)
        if (let Some(opRet) <- scope_.getGlobal(name)){
            ret = opRet
            if (let Some(opValue) <- ret[2]){
                return opValue
            } else {
                throw CjcjRuntimeErrorWithLocation(ErrorCode.UNINITIALIZED_VAR, "cannot ref ${name}because it is not initialized", ref)
            }
        } else {
                throw CjcjRuntimeErrorWithLocation(ErrorCode.UNDEFINED_VAR, "cannot ref ${name}because it is not defined", ref)
        }
    }

    public open override func visit(block: Block): Value {
        // println("enter block")
        scope_ = Environment<String, (TokenKind, TokenKind, ?Value)>(scope_)
        var ret = Value.VUnit
        for (stmt in block.nodes.iterator()) {
            ret = stmt.traverse(this)
        }
        if (let Some(parent) <- scope_.enclosing) {
            scope_ = parent
            // println("exit scope")
        }
        return ret
    }

    public open override func visit(expr: IfExpr): Value {
        // println("enter if")
        let condition = expr.condition.traverse(this)
        // let ifBlock = expr.ifBlock.traverse(this)
        // let elseBranch = expr.elseBranch.traverse(this)

        match (condition){
            case VBoolean(true) => return expr.ifBlock.traverse(this)
            case VBoolean(false) => return expr.elseBranch.traverse(this)
            case _ => throw CjcjRuntimeErrorWithLocation(ErrorCode.IF_TYPE_MISMATCH,"${condition} is not a boolean", expr)
        }

    }

    public open override func visit(expr: WhileExpr): Value {
        // println("enter while")
        whileDepth++
        try {
            while (true){
                try {
                    match (expr.condition.traverse(this)) {
                    case VBoolean(true) => expr.block.traverse(this)
                    case VBoolean(false) => break
                    case c => throw CjcjRuntimeErrorWithLocation(ErrorCode.WHILE_TYPE_MISMATCH,
                            "${c} is not a boolean", expr)
                    }
                } catch (e: ContinueException){
                    continue
                }
            }
        } catch (e:BreakException) {
        } finally {
            whileDepth--
        }

        return VUnit
    }

    public open override func visit(call: CallExpr): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Call Expression")
    }

    public open override func visit(_: ReturnExpr): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Return Expression")
    }

    public open override func visit(jmp: JumpExpr): Value {
        let name: TokenKind = jmp.keyword.kind
        match (name){
            case TokenKind.BREAK => 
                if (whileDepth <= 0){
                    throw CjcjRuntimeErrorWithLocation(ErrorCode.BREAK_OUTSIDE_LOOP, "break error", jmp)
                }
                throw BreakException()
            case TokenKind.CONTINUE => 
                if (whileDepth <= 0){
                    throw CjcjRuntimeErrorWithLocation(ErrorCode.CONTINUE_OUTSIDE_LOOP, "continue error", jmp)
                }
                throw ContinueException()
            case _ => throw Lab1TodoException("unknown jumpexpr kind")
        }
        throw Lab1TodoException("Jump Expression Evaluation Not Implemented")
    }

    public open override func visit(decl: VarDecl): Value {
        let identifier = decl.identifier.value
        let keyword = decl.keyword.kind
        let declType: TokenKind
        let value: Value
        let tupleValue: (TokenKind, TokenKind, ?Value)
        if (scope_.getLocal(identifier).isSome()){
            throw CjcjRuntimeErrorWithLocation(ErrorCode.DUPLICATED_DEF,
            "Multiple define of value ${identifier}", decl)
        }
        if (let Some(inittype) <- decl.declType){
            // 有初始化的T
            declType = inittype.typeName.kind
            if (let Some(initExpr) <- decl.initializer) {
                // 有初始值
                value = initExpr.traverse(this)
                let valueType = match (value){
                    case VInteger(a) => TokenKind.INT64
                    case VString(a) => TokenKind.STRING_LITERAL
                    case VBoolean(a) => TokenKind.BOOLEAN
                    case VUnit => TokenKind.UNIT
                }
                if (valueType != declType){
                    throw CjcjRuntimeErrorWithLocation(ErrorCode.DEF_TYPE_MISMATCH,
                    "declare kind ${declType} cannot match with init kind ${valueType}", decl)
                } else {
                    tupleValue = (keyword, valueType, value)
                }
            } else {
                tupleValue = (keyword, declType, None)
            }
        } else {
            // 无初始化的T
            if (let Some(initExpr) <- decl.initializer) {
                // 有初始值
                value = initExpr.traverse(this)
                let valueType = match (value){
                    case VInteger(a) => TokenKind.INT64
                    case VString(a) => TokenKind.STRING_LITERAL
                    case VBoolean(a) => TokenKind.BOOLEAN
                    case VUnit => TokenKind.UNIT
                }
                tupleValue = (keyword, valueType, value)
            } else {
                // ??既没有初始化类型，也没有初始值应该报错
                throw Lab1TodoException("既没有初始化类型，也没有初始值应该报错")
            }
        }
        scope_.declare(identifier, tupleValue)
        return VUnit
        // throw Lab1TodoException("Variable Declaration Evaluation Not Implemented") 
    }

    public open override func visit(_: FuncParam): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Function Paramters")
    }

    public open override func visit(_: FuncDecl): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Function Declaration")
    }

    public open override func visit(_: MainDecl): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Main Declaration")
    }

    public open override func visit(_: ClassDecl): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Class Declaration")
    }

    public open override func visit(_: Body): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Body")
    }

    public open override func visit(arg: Argument): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Argument")
    }

    public open override func visit(_: TypeNode): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Type Node")
    }

    public open override func visit(_: PrimitiveType): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Primitive Types")
    }

    public open override func visit(_: RefType): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Reference Type")
    }

    public open override func visit(_: VariableReference): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Variable Reference (ASG)")
    }

    public open override func visit(_: FuncReference): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Function Reference (ASG)")
    }

    public open override func visit(_: ClassReference): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Class Reference (ASG)")
    }

    public open override func visit(_: VarDeclWithRef): Value {
        throw UnsupportedException(
            "Unimplemented method for Visitor : Variable Declaration with" + "References Stored (ASG)")
    }

    public open override func visit(_: FuncDeclWithRef): Value {
        throw UnsupportedException(
            "Unimplemented method for Visitor : Function Declaration with" + "References Stored (ASG)")
    }

    public open override func visit(_: MainDeclWithRef): Value {
        throw UnsupportedException(
            "Unimplemented method for Visitor : Main Declaration with" + "References Stored (ASG)")
    }

    public open override func visit(_: ClassDeclWithRef): Value {
        throw UnsupportedException(
            "Unimplemented method for Visitor : Class Declaration with" + "References Stored (ASG)")
    }

    public open override func visit(_: MemberAccess): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Member Access")
    }

    public open override func visit(_: PrimitiveTypeExpr): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Primitive type expression")
    }

    public open override func visit(_: RefExprWithRef): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Reference expression with reference")
    }

    public open override func visit(_: ThisSuperExpr): Value {
        throw UnsupportedException("Unimplemented method for Visitor : This Super expression")
    }

    public open override func visit(_: ThisSuperReference): Value {
        throw UnsupportedException("Unimplemented method for Visitor : This Super reference")
    }

    public open override func visit(_: CallExprWithRef): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Call expression with reference")
    }

    public open override func visit(_: MemberAccessWithRef): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Member access with reference")
    }

    public open override func visit(_: InterfaceDecl): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Interface Declaration")
    }

    public open override func visit(_: InterfaceDeclWithRef): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Interface Declaration with reference")
    }

    public open override func visit(_: InterfaceReference): Value {
        throw UnsupportedException("Unimplemented method for Visitor : Interface Reference")
    }
}
