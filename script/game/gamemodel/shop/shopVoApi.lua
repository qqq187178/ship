shopVoApi={
    shopItemTb={},
    PlatshopItemTb={},
}

function shopVoApi:getShopItemBySid(sid)
    for  k,v in pairs(propCfg) do
        if tonumber(v.sid)==tonumber(sid) then
            return v
        end
    end
    return nil
end
function shopVoApi:clear()
    self.shopItemTb={}
    self.PlatshopItemTb={}
    propCfg["p393"].isSell=1
    propCfg["p397"].isSell=1
    propCfg["p394"].isSell=1
    propCfg["p398"].isSell=1
    propCfg["p395"].isSell=1
    propCfg["p399"].isSell=1
    propCfg["p396"].isSell=1
    propCfg["p400"].isSell=1

    -- 超级装备道具可买
    propCfg["p4001"].isSell=1
    propCfg["p4002"].isSell=1
    propCfg["p4003"].isSell=1
    propCfg["p4004"].isSell=1
    propCfg["p4005"].isSell=1
    propCfg["p4006"].isSell=1

    propCfg["p3001"].isSell=1

    propCfg["p3430"].isSell=1
    propCfg["p3431"].isSell=1
    propCfg["p3432"].isSell=1

    propCfg["p4201"].isSell=1
    propCfg["p4202"].isSell=1
    propCfg["p4203"].isSell=1
    propCfg["p4204"].isSell=1
    propCfg["p4205"].isSell=1
    propCfg["p4206"].isSell=1

    propCfg["p5311"].isSell=1
    propCfg["p5312"].isSell=1
    propCfg["p5313"].isSell=1
    propCfg["p5331"].isSell=1

    propCfg["p5196"].isSell=1
    propCfg["p5197"].isSell=1
end

function shopVoApi:getShopItemTb()
    if self.shopItemTb and SizeOfTable(self.shopItemTb)==0 then
        self:setShopItemTb()
    end
    return self.shopItemTb
end

function shopVoApi:setShopItemTb()
    for i=1,4 do
        local tb = self:getShopItemByType(i)
        self.shopItemTb[i]=tb
    end
end


function shopVoApi:getShopItemByType(type)
    local tab={};
    for k,v in pairs(playerVoApi:getMaxLvByKey("newTankBuilding")) do
        if v==10006 then
            propCfg["p393"].isSell=0
            propCfg["p397"].isSell=0
        elseif v==10016 then
            propCfg["p394"].isSell=0
            propCfg["p398"].isSell=0
        elseif v==10026 then
            propCfg["p395"].isSell=0
            propCfg["p399"].isSell=0
        elseif v==10036 then
            propCfg["p396"].isSell=0
            propCfg["p400"].isSell=0
        end
    end

    -- 超级装备道具不可买
    if base.superEquipSwitch~=1 then
        propCfg["p4001"].isSell=0
        propCfg["p4002"].isSell=0
        propCfg["p4003"].isSell=0
        propCfg["p4004"].isSell=0
        propCfg["p4005"].isSell=0
        propCfg["p4006"].isSell=0
    end

    if base.baseSkinSwitch ~= 1 then
        propCfg["p3001"].isSell=0
    end

    if base.allianceDomainWar~=1 then
        propCfg["p3430"].isSell=0
        propCfg["p3431"].isSell=0
        propCfg["p3432"].isSell=0
    end
    if base.plane~=1 then
        propCfg["p4201"].isSell=0
        propCfg["p4202"].isSell=0
        propCfg["p4203"].isSell=0
        propCfg["p4204"].isSell=0
        propCfg["p4205"].isSell=0
        propCfg["p4206"].isSell=0
    end

    -- 红色装备
    if base.redEquipSwitch~=1 then
        propCfg["p5311"].isSell=0
        propCfg["p5312"].isSell=0
        propCfg["p5313"].isSell=0
    end

    if base.seTechTreeSwitch~=1 then
        propCfg["p5331"].isSell=0
    end

    if base.tacticalSwitch ~= 1 then
        propCfg["p5196"].isSell=0
        propCfg["p5197"].isSell=0
    end


    for  k,v in pairs(propCfg) do
    
        if tonumber(v.isSell)==1 then

                if type==-1 or tonumber(v.type)==type then
                    table.insert(tab,v)
                end
        end

    end

  table.sort(tab,function(a,b) return a.sortId<b.sortId end)
    return tab;
    
end

function shopVoApi:getIslandState()
    
    local tab={};
    for  k,v in pairs(propCfg) do
    
        if tonumber(v.sid)==11 or tonumber(v.sid)==12 or tonumber(v.sid)==13 or tonumber(v.sid)==14 then
            table.insert(tab,v)
        end

    end
    table.sort(tab,function(a,b) return a.sortId<b.sortId end)
    return tab;

end

function shopVoApi:getGoldResources()
    
    local tab={};
    for  k,v in pairs(propCfg) do
    
        if tonumber(v.sid)==11 or tonumber(v.sid)==12 or tonumber(v.sid)==13 or tonumber(v.sid)==14 then
            table.insert(tab,v)
        end

    end
    table.sort(tab,function(a,b) return a.sortId<b.sortId end)
    return tab;

end

function shopVoApi:getWorkShopResources()
    
    local tab={};
    for  k,v in pairs(propCfg) do
    
        if tonumber(v.sid)==6 or tonumber(v.sid)==7 or tonumber(v.sid)==8 or tonumber(v.sid)==9 or tonumber(v.sid)==10 or tonumber(v.sid)==13 then
            table.insert(tab,v)
        end

    end
    table.sort(tab,function(a,b) return a.sortId<b.sortId end)
    return tab;

end

function shopVoApi:showPropDialog(layerNum,isGuide,isShop)
    local td
    if isShop and isShop==1 then
        require "luascript/script/game/scene/gamedialog/shopDialog"
        td=shopDialog:new(layerNum,isGuide)
        local tbArr={getlocal("bundle"),getlocal("market")}
        --test data
        if(base.isPlatShopOpen==1 and platCfg.platShopCfg[G_curPlatName()])then
        --if(true)then
        --test end
            tbArr={getlocal("market"),getlocal("shop_tab_platItems")}
           -- tbArr={getlocal("bundle"),getlocal("market"),getlocal("shop_tab_platItems")}
        else
            tbArr=nil
        end
        local tbArrSub={getlocal("resource"),getlocal("help4_t3"),getlocal("chestText"),getlocal("otherText")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,tbArrSub,nil,getlocal("market"),false,layerNum)
        sceneGame:addChild(dialog,layerNum)
    else
        require "luascript/script/game/scene/gamedialog/propDialog"
        td=propDialog:new(layerNum,isGuide)
        local tbArrSub={getlocal("resource"),getlocal("help4_t3"),getlocal("chestText"),getlocal("otherText")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,tbArrSub,nil,getlocal("prop"),false,layerNum,{tabDisplayType="newBag"})
        sceneGame:addChild(dialog,layerNum)
    end



    return td
end

function shopVoApi:getPlatShopItemTb()
    if self.shopItemTb and SizeOfTable(self.shopItemTb)==0 then
        self:setPlatShopItemTb()
    end
    return self.PlatshopItemTb
end

function shopVoApi:setPlatShopItemTb()
    for i=1,4 do
        local tb = self:getPlatShopItemByType(i)
        self.PlatshopItemTb[i]=tb
    end
end

function shopVoApi:getPlatShopItemByType(type)
    local tab={}
    for k,v in pairs(playerVoApi:getMaxLvByKey("newTankBuilding")) do
        if v==10006 then
            propCfg["p393"].isSell=0
            propCfg["p397"].isSell=0
        elseif v==10016 then
            propCfg["p394"].isSell=0
            propCfg["p398"].isSell=0
        elseif v==10026 then
            propCfg["p395"].isSell=0
            propCfg["p399"].isSell=0
        elseif v==10036 then
            propCfg["p396"].isSell=0
            propCfg["p400"].isSell=0
        end
    end
    if platCfg.platShopCfg[G_curPlatName()] then
    local itemIDTb=platCfg.platShopCfg[G_curPlatName()]["item"]
        for k,v in pairs(itemIDTb) do
            local cfg=propCfg[v]
                if type==-1 or tonumber(cfg.type)==type then
                    if G_curPlatName()=="androidkunlun" or G_curPlatName()=="14" or G_curPlatName()=="androidkunlun1mobile" then
                        if v~="p12" and v~="p42" and v~="p11" and v~="p43" then
                            table.insert(tab,cfg)
                        end
                    else
                        table.insert(tab,cfg)
                    end
                end
        end
        table.sort(tab,function(a,b) return a.sortId<b.sortId end)
    end
    return tab
end
