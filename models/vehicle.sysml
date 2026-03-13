/**
 * SysMLv2 PoC サンプルモデル
 * 簡易的な車両構造の定義
 */
package VehicleModel {

    // パーツ定義
    part def Vehicle {
        doc /* 車両全体の定義 */
    }

    part def Engine {
        doc /* エンジンの定義 */
        attribute horsePower : ScalarValues::Real;
    }

    part def Wheel {
        doc /* 車輪の定義 */
        attribute diameter : ScalarValues::Real;
    }

    part def Body {
        doc /* 車体の定義 */
    }

    // 車両の構成
    part vehicle : Vehicle {
        part engine : Engine {
            attribute redefines horsePower = 150.0;
        }
        part frontLeftWheel : Wheel {
            attribute redefines diameter = 18.0;
        }
        part frontRightWheel : Wheel {
            attribute redefines diameter = 18.0;
        }
        part rearLeftWheel : Wheel {
            attribute redefines diameter = 18.0;
        }
        part rearRightWheel : Wheel {
            attribute redefines diameter = 18.0;
        }
        part body : Body;
    }
}
