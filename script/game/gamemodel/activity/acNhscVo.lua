acNhscVo = dailyActivityVo:new()
function acNhscVo:new(type)
    local nc = {}
    nc.type = type
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/nhscCfg"
    self.initLocalCfg = 0 -- 是否已加载本地配置
    
    return nc
end

function acNhscVo:updateData(data)
    if data ~= nil then
        -- print_r(data, "acNhscVo")
        
        --外观展示（1-春节版，2-日常版）
        self.appear = 1

        if(data.cfg and nhscCfg["cfg"..data.cfg] and self.initLocalCfg == 0)then
            local cfg = nhscCfg["cfg"..data.cfg]
            --货物数量（几个奖池，几个展示位）
            self.goodsNum = cfg.goodsNum
            --拼单列表格子数（同时也是活动初始NPC单子的数量）
            self.partList = cfg.partList
            --单子加速保底时间（即单子再如何加速，最后的X秒将无法加速，可以理解为最后X秒是一个固定的计时器，富贵不能淫，贫贱不能移，威武不能屈）
            --而且这个是不再刷新在列表中的时间标准。发起拼单人只剩这点时间时，其他人原来刷出来他了可以接着拼，直到发起人单子结束，但是其他人将不再能刷到这个单子。）
            self.baseTime = cfg.baseTime
            --每钻加速时间（钻石价值时间）（单位：秒）
            self.timeWorth = cfg.timeWorth
            --拼单列表每日免费刷新次数
            self.freeTime = cfg.freeTime
            --拼单人数上限
            self.partNum = cfg.partNum
            --每人减少总时间的百分比
            self.reduceRate = cfg.reduceRate
            --提货单这个道具标识一下
            self.itemNeed = cfg.itemNeed
            --刷新需要的钻石数（注意有一个特殊处理，如果没能刷出来单子（也就是说目前没有能拼的单了），不要扣钻）
            self.refreshCost = cfg.refreshCost
            --切换奖池需要的运货单子数（也就是运十次后就由p1-p4切换为p11-p14）
            self.changePool = cfg.changePool
            --初始给的商品位置（随机出类别后显示这个位置的商品，相当于初始优惠）
            self.initialPlace = cfg.initialPlace
            --商品列表（注意是根据栏位分的组）（color：品质，1-4：绿蓝紫橙。Num：需求提货单数量。Time：提货时间（单位：秒）r：奖励
            self.giftList = cfg.giftList
            --随机任务列表
            self.taskList1 = cfg.taskList1
            --固定任务列表
            self.taskList2 = cfg.taskList2
            --不同品质消耗的提货单数量
            self.itemNum = cfg.itemNum
            ---不同品质消耗的时间
            self.timeNum = cfg.timeNum
            
            self.initLocalCfg = 1
        end
        
        --------------------------------------
        -- 玩家当前拥有的提货单
        if data.nhsc_a1 then
            self.nhsc_a1 = data.nhsc_a1
        end
        
        -- 任务列表
        -- [ // 签到
        --     2, // 类型 taskList1 / taskList2
        --     1, // 在taskList1 / taskList2中的下标
        --     0, // 签到零点时间戳 客户端可以判断如果跟当前零点不一致 为可以签到
        --     0 // 累计签到次数
        -- ],
        -- [ // 随机任务1
        --     1, // 类型
        --     2, // 下标
        --     0, // 已完成的次数
        --     0
        -- ],
        -- [ // 随机任务2
        --     1,
        --     4,
        --     0,
        --     0
        -- ],
        -- [ // 购买礼包
        --     2, // 类型
        --     2, // 下标
        --     0 // 购买次数
        -- ],
        -- [ // 消费钻石
        --     2, // 类型
        --     3, // 下标
        --     0, // 已领取次数 判断领取次数上限用
        --     0, // 可领取次数 大于0则可以领取
        --     0 // 多余的不够领取一次奖励的钻石数量
        -- ]
        if data.tlist then
            self.tlist = data.tlist
        end
        
        -- //大于零 表示有参与的运单
        if data.join then
            self.join = data.join
        end
        
        -- //自己发起的运单 如果不等于0,是个字符串含z(如"z477") 则 orderlist中会有对应的数据
        if data.order then
            self.order = data.order
        end
        
        -- // 运单、拼单信息 //自己参与的运单或者可选择的拼单列表 如果join大于0 则table中只会有一条记录且为自己参与的
        -- [ // 自己发起的运单
        --     3, // 运单id
        --     3, // 所在组
        --     7, // 所在组中的物品下标
        --     0, // 已参与人数
        --     2004463372 // 结束时间节点
        -- ]
        if data.orderlist then
            self.orderlist = data.orderlist
        end
        
        -- //个人可选的运单列表
        -- //下标对应组 值对应组下面的物品下标
        if data.gdlist then
            self.gdlist = data.gdlist
        end
        
        -- //刷新可参与拼单列表冷却时间
        if data.cd then
            self.cd = data.cd
        end
        
        if data.t then
            self.t = data.t
        end
        
        if data.v then
            self.v = data.v
        end

        -- 活动开始时间
        if data.st then
            self.st = data.st
        end

        -- 活动结束时间
        if data.et then
            self.et = data.et
        end

    end
end

function acNhscVo:resetData()
    self.v = 0
end
