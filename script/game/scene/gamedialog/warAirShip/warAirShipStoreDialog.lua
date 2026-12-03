-- 战争飞艇 仓库
warAirShipStoreDialog=commonDialog:new()

function warAirShipStoreDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self


    self.curTabIdx=1
    return nc
end

function warAirShipStoreDialog:dispose()
    -- G_rp("public/heroMinister", 1)
    G_rp("public/warAirShip/warAirShip_streng", 1)
    G_rp("public/warAirShip/warAirShip_techTree", 1)

    self.curTabIdx=1
end

function warAirShipStoreDialog:resetTab()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-80)
        if (index+1)==self.curTabIdx then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function warAirShipStoreDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.curTabIdx= idx + 1
                self:updateUI()
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function warAirShipStoreDialog:initTableView()

    -- G_ap("public/heroMinister", 1, true)
    G_ap("public/warAirShip/warAirShip_streng", 1, true)
    G_ap("public/warAirShip/warAirShip_techTree", 1, true)

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- 防止顶部点穿
    local topTouchBlock=G_addScale9Sp(self.bgLayer, ccp(0, G_SH-150), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 200), {anchorCcp=ccp(0,0), layerNum=self.layerNum, childNum=100, touchNum=2, opacity=0})

    local sy=G_SH-110

    self.bagTb=warAirShipStoreVoApi:getBagTb()

    local rdTb=self.bagTb[self.curTabIdx]
    local len=0
    for k,v in pairs(rdTb) do
        len=len+1
    end
    self.cellH=math.ceil(len/5)*120

    self.tvW=G_SW
    self.tvH=sy-35
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local function getCellHFun()
        return self.cellH or self.tvH
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum+1, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.cellH, self.tvLen, {getCellHFun=getCellHFun})

    self:tabClick(0)
end

function warAirShipStoreDialog:tvHandler(cell,idx,cellH)
    local rdTb=self.bagTb[self.curTabIdx]
    self:showTab(cell,idx,cellH, rdTb)
end

function warAirShipStoreDialog:showTab(cell,idx,cellH, dataTb)
    
    local function hcFun(tag)
        local item=dataTb[tag].item

        local aType = string.sub(item.key,1,1)
        local bType = string.sub(item.key,1,2)
        if aType=="p" then
            return true
        elseif aType=="f" then
            local cfg=airshipCfg.fragmentList[item.key]
            local shipInfo=warAirShipVoApi:getInfoByShipId(cfg.composeAid)
            if shipInfo.noHas==true then
                local function callBack()
                    self:close()
                    local id=tonumber(string.sub(item.key,2))
                    warAirShipVoApi:showStrengDialog(nil, self.layerNum+1, nil, id)
                end
                warAirShipVoApi:showHCDialog(self.layerNum+1, item, cfg, callBack)
            else
                -- 分解飞船碎片
                local function fjFun()
                    self:updateUI()
                end
                warAirShipVoApi:showFJDialog(self.layerNum+1, item, cfg, fjFun)
            end
        elseif aType=="s" then
            if bType=="sf" then
                local cfg=airshipCfg.sfragmentList[item.key]
                if cfg.composeSid==nil then
                    return true
                end
                local hasNum=warAirShipVoApi:getNumByPid(cfg.composeSid)
                local function callFun()
                    self:updateUI()
                end
                if hasNum>0 then
                    -- 核心碎片分解
                    local function fjFun()
                        self:updateUI()
                    end
                    warAirShipVoApi:showFJDialog(self.layerNum+1, item, cfg, callFun)
                else
                    -- 碎片合成核心
                    warAirShipVoApi:showHCDialog(self.layerNum+1, item, cfg, callFun)
                end
            else
                -- 核心升级
                local function lvCallFun()
                    self:updateUI()
                end
                warAirShipVoApi:showHXLvInfo(self.layerNum+1, item.key, sid, lvCallFun, "levelup")
            end
        end
        return false
    end

    for k,v in pairs(dataTb) do
        local x=(k-1)%5
        local y=math.ceil(k/5)-1
        local itemW=100
        local pos=ccp(30+x*(itemW+20), self.cellH-y*(itemW+20)-10)

        if airshipCfg.skill[v.item.key] then
            local icon,scale,numLabel=G_addItem(cell, self.layerNum, pos, itemW, v.item, {anchorCcp=ccp(0,1), callFun=hcFun, touchNum=1, tag=k, isShowNum=false, isHideInfoPanelNum=true})
            -- G_addLb(cell, ccp(pos.x+itemW-5, pos.y-itemW+5), G_LV()..warAirShipVoApi:getWeaponsLvById(v.item.key), 16, {anchorCcp=ccp(1,0)})
            G_addLb(icon, ccp(G_getW(icon) - 5, 3), G_LV()..warAirShipVoApi:getWeaponsLvById(v.item.key), 18, {anchorCcp=ccp(1,0)})
        else
            local icon = G_addItem(cell, self.layerNum, pos, itemW, v.item, {anchorCcp=ccp(0,1), callFun=hcFun, touchNum=1, tag=k, isShowNum=false, isHideInfoPanelNum=true})
            G_addLb(icon, ccp(G_getW(icon) - 5, 3), "x"..FormatNumber(v.item.num), 18, {anchorCcp=ccp(1,0)})
        end

        -- if k=="weapons" then
        --     v.item.num=G_LV()..warAirShipVoApi:getWeaponsLvById(v.item.key)
        -- end
        -- G_addItem(cell, self.layerNum, pos, itemW, v.item, {anchorCcp=ccp(0,1), callFun=hcFun, touchNum=2, tag=k, isShowNum=true, isHideInfoPanelNum=true})
    end
end

function warAirShipStoreDialog:updateUI()
    self.bagTb=warAirShipStoreVoApi:getBagTb()
    if self and self.tv then
        local rdTb=self.bagTb[self.curTabIdx]
        local len=0
        for k,v in pairs(rdTb) do
            len=len+1
        end
        self.cellH=math.ceil(len/5)*120
        self.tv:reloadData()
    end
end
