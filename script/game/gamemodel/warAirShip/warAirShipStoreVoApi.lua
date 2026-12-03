-- 战争飞艇
warAirShipStoreVoApi={
}

-- 清理数据
function warAirShipStoreVoApi:clear()
end

function warAirShipStoreVoApi:getBagTb()
    self.bagTb=warAirShipVoApi:getBagTb()

    -- self.bagTb.props={p1=1} --道具
    -- self.bagTb.wf={sf1=1} --武器碎片
    -- self.bagTb.weapons={s101=1} --武器
    -- self.bagTb.af={f1=1} --飞艇碎片


    local tb={{},{}}
    for k,v in pairs(self.bagTb) do
        for m,n in pairs(v) do
            local cfg=warAirShipVoApi:getCfgByPid(m)
            print("s.....", k, m, n)
            cfg.num=n
            cfg.order=cfg.order or 0
            cfg.item={}
            cfg.item["airs"]={}
            cfg.item["airs"][m]=n
            if k=="weapons" then
                cfg.item["airs"][m]=1
            end
            cfg.item=FormatItem(cfg.item)[1]
            table.insert(tb[cfg.tab or 1], cfg)
        end
    end

    for k,v in pairs(tb) do
        local function sortFun(a,b)
            return a.order<b.order
        end
        table.sort(v, sortFun)
    end
    
    return tb
end

-- 获取某种道具的当前拥有数量
function warAirShipStoreVoApi:getItemCount(key)
    local ownNum = 0
    local typeTwo = string.sub(key,1,2)
    local bagTb = warAirShipVoApi:getBagTb(typeTwo)
    for k, v in pairs(bagTb) do
        if k == key then
            ownNum = v
            do break end
        end
    end

    return ownNum
end