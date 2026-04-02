/**
 * 订单金额计算单元测试
 * 测试订单相关的金额计算逻辑
 */

// ==================== 订单金额计算逻辑 ====================

/**
 * 计算订单总价
 */
function calculateOrderTotal(items) {
  return items.reduce((total, item) => {
    return total + (item.price * item.quantity);
  }, 0);
}

/**
 * 应用折扣
 */
function applyDiscount(total, discountType, discountValue) {
  if (discountType === 'percentage') {
    return total * (1 - discountValue / 100);
  } else if (discountType === 'fixed') {
    return Math.max(0, total - discountValue);
  }
  return total;
}

/**
 * 计算最终支付金额（含税费）
 */
function calculateFinalPayment(subtotal, taxRate = 0.06, couponDiscount = 0) {
  const tax = subtotal * taxRate;
  const total = subtotal + tax - couponDiscount;
  return Math.round(total * 100) / 100; // 保留2位小数
}

/**
 * 计算分销佣金（订单级）
 */
function calculateDistributionCommission(orderTotal, commissionRate = 0.1) {
  return Math.round(orderTotal * commissionRate * 100) / 100;
}

/**
 * 计算多级分销佣金
 */
function calculateMultiLevelCommission(orderTotal, levels = [0.05, 0.03, 0.02]) {
  let remaining = orderTotal;
  const commissions = [];
  
  for (const rate of levels) {
    const commission = Math.round(remaining * rate * 100) / 100;
    commissions.push(commission);
    remaining -= commission;
  }
  
  return {
    commissions,
    total: Math.round((orderTotal - remaining) * 100) / 100,
    remaining
  };
}

/**
 * 计算退款金额（按比例）
 */
function calculateRefundAmount(orderAmount, refundRatio = 1.0) {
  return Math.round(orderAmount * refundRatio * 100) / 100;
}

/**
 * 订单状态流转验证
 */
function canTransitionOrderStatus(fromStatus, toStatus) {
  const TRANSITIONS = {
    'pending': ['paid', 'cancelled'],
    'paid': ['refunding', 'used'],
    'refunding': ['refunded', 'rejected'],
    'rejected': ['paid'],
    'used': [],
    'cancelled': [],
    'expired': [],
    'refunded': []
  };
  
  return TRANSITIONS[fromStatus]?.includes(toStatus) || false;
}

describe('订单金额计算', () => {
  
  describe('calculateOrderTotal()', () => {
    test('空订单应返回0', () => {
      expect(calculateOrderTotal([])).toBe(0);
    });
    
    test('单商品订单应正确计算', () => {
      const items = [{ price: 100, quantity: 1 }];
      expect(calculateOrderTotal(items)).toBe(100);
    });
    
    test('多商品订单应正确累加', () => {
      const items = [
        { price: 60, quantity: 1 },   // 故宫门票
        { price: 45, quantity: 2 },   // 长城门票 x2
        { price: 150, quantity: 1 }   // 酒店一晚
      ];
      expect(calculateOrderTotal(items)).toBe(300);
    });
    
    test('数量为0的商品不应计入', () => {
      const items = [
        { price: 100, quantity: 1 },
        { price: 200, quantity: 0 },
        { price: 50, quantity: 3 }
      ];
      expect(calculateOrderTotal(items)).toBe(250);
    });
    
    test('景点套票场景：北京两日游', () => {
      const items = [
        { name: '故宫门票', price: 60, quantity: 2 },
        { name: '长城门票', price: 45, quantity: 2 },
        { name: '颐和园门票', price: 30, quantity: 2 }
      ];
      expect(calculateOrderTotal(items)).toBe(270);
    });
  });
  
  describe('applyDiscount()', () => {
    test('百分比折扣应正确计算', () => {
      const result = applyDiscount(1000, 'percentage', 10);
      expect(result).toBe(900);
    });
    
    test('固定金额折扣应正确计算', () => {
      const result = applyDiscount(1000, 'fixed', 100);
      expect(result).toBe(900);
    });
    
    test('固定金额折扣不能为负', () => {
      const result = applyDiscount(50, 'fixed', 100);
      expect(result).toBe(0);
    });
    
    test('无折扣类型应返回原价', () => {
      const result = applyDiscount(1000, 'none', 0);
      expect(result).toBe(1000);
    });
    
    test('5折优惠场景', () => {
      const result = applyDiscount(399, 'percentage', 50); // 迪士尼门票原价
      expect(result).toBe(199.5);
    });
    
    test('满减100优惠场景', () => {
      const result = applyDiscount(500, 'fixed', 100);
      expect(result).toBe(400);
    });
  });
  
  describe('calculateFinalPayment()', () => {
    test('标准税费计算', () => {
      const result = calculateFinalPayment(1000, 0.06, 0);
      expect(result).toBe(1060); // 1000 + 60税
    });
    
    test('含优惠券抵扣', () => {
      const result = calculateFinalPayment(1000, 0.06, 50);
      expect(result).toBe(1010); // 1000 + 60税 - 50优惠
    });
    
    test('税费为0的场景', () => {
      const result = calculateFinalPayment(1000, 0, 0);
      expect(result).toBe(1000);
    });
    
    test('四舍五入保留2位小数', () => {
      const result = calculateFinalPayment(333.33, 0.06, 0);
      expect(result).toBe(353.33); // 333.33 + 19.9998 ≈ 353.33
    });
    
    test('景点门票实际场景', () => {
      // 故宫60 + 长城45 + 交通100 = 205
      const subtotal = 205;
      const result = calculateFinalPayment(subtotal, 0.06, 0);
      expect(result).toBe(217.30);
    });
  });
  
  describe('calculateDistributionCommission()', () => {
    test('标准10%佣金', () => {
      const commission = calculateDistributionCommission(1000, 0.1);
      expect(commission).toBe(100);
    });
    
    test('0%佣金率', () => {
      const commission = calculateDistributionCommission(1000, 0);
      expect(commission).toBe(0);
    });
    
    test('实际订单场景：佣金计算', () => {
      const orderAmount = 1500; // 酒店+门票+餐饮
      const commission = calculateDistributionCommission(orderAmount, 0.1);
      expect(commission).toBe(150);
    });
  });
  
  describe('calculateMultiLevelCommission()', () => {
    test('三级分销场景（级差计算）', () => {
      // 每级佣金从前一级剩余中计算
      const result = calculateMultiLevelCommission(1000, [0.05, 0.03, 0.02]);
      
      expect(result.commissions[0]).toBe(50);      // 1000 * 0.05
      expect(result.commissions[1]).toBeCloseTo(28.5);  // 950 * 0.03
      expect(result.commissions[2]).toBeCloseTo(18.43); // 921.5 * 0.02
      expect(result.total).toBeCloseTo(96.93);
      expect(result.remaining).toBeCloseTo(903.07);
    });
    
    test('实际分销场景（级差）', () => {
      const orderAmount = 500;
      const result = calculateMultiLevelCommission(orderAmount, [0.05, 0.03, 0.02]);
      
      expect(result.total).toBeLessThan(50); // 小于5%因为级差计算
      expect(result.remaining).toBeGreaterThan(450);
    });
  });
  
  describe('calculateRefundAmount()', () => {
    test('全额退款', () => {
      const refund = calculateRefundAmount(1000, 1.0);
      expect(refund).toBe(1000);
    });
    
    test('50%退款', () => {
      const refund = calculateRefundAmount(1000, 0.5);
      expect(refund).toBe(500);
    });
    
    test('不可退场景', () => {
      const refund = calculateRefundAmount(1000, 0);
      expect(refund).toBe(0);
    });
  });
  
  describe('订单状态流转', () => {
    test('pending可以转为paid或cancelled', () => {
      expect(canTransitionOrderStatus('pending', 'paid')).toBe(true);
      expect(canTransitionOrderStatus('pending', 'cancelled')).toBe(true);
    });
    
    test('paid只能转为refunding或used', () => {
      expect(canTransitionOrderStatus('paid', 'refunding')).toBe(true);
      expect(canTransitionOrderStatus('paid', 'used')).toBe(true);
      expect(canTransitionOrderStatus('paid', 'cancelled')).toBe(false);
    });
    
    test('已完成的订单不可变更状态', () => {
      expect(canTransitionOrderStatus('used', 'cancelled')).toBe(false);
      expect(canTransitionOrderStatus('cancelled', 'paid')).toBe(false);
    });
    
    test('refunding可以转为refunded或rejected', () => {
      expect(canTransitionOrderStatus('refunding', 'refunded')).toBe(true);
      expect(canTransitionOrderStatus('refunding', 'rejected')).toBe(true);
    });
    
    test('rejected可以重新支付', () => {
      expect(canTransitionOrderStatus('rejected', 'paid')).toBe(true);
    });
  });
  
  describe('综合订单场景测试', () => {
    test('北京3日游订单', () => {
      const items = [
        { name: '故宫门票', price: 60, quantity: 2 },
        { name: '长城门票', price: 45, quantity: 2 },
        { name: '酒店2晚', price: 400, quantity: 1 }
      ];
      
      const subtotal = calculateOrderTotal(items);
      expect(subtotal).toBe(610); // 60*2 + 45*2 + 400*1 = 120 + 90 + 400
      
      const afterDiscount = applyDiscount(subtotal, 'percentage', 10);
      expect(afterDiscount).toBe(549); // 610 * 0.9
      
      const final = calculateFinalPayment(afterDiscount, 0.06, 0);
      expect(final).toBe(581.94); // 549 + 32.94
      
      const commission = calculateDistributionCommission(final, 0.1);
      expect(commission).toBe(58.19);
    });
    
    test('张家界3日游订单含优惠券', () => {
      const items = [
        { name: '森林公园门票', price: 225, quantity: 1 },
        { name: '天门山门票', price: 219, quantity: 1 },
        { name: '酒店2晚', price: 340, quantity: 1 }
      ];
      
      const subtotal = calculateOrderTotal(items);
      expect(subtotal).toBe(784); // 225 + 219 + 340
      
      const afterCoupon = applyDiscount(subtotal, 'fixed', 100);
      expect(afterCoupon).toBe(684); // 784 - 100
      
      const final = calculateFinalPayment(afterCoupon, 0.06, 50);
      expect(final).toBe(675.04); // 684 + 41.04 - 50
    });
  });
});
