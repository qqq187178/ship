
acLhljBoxNavalPortNode= newSmallDialog:new()

function acLhljBoxNavalPortNode:new(layerNum,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.blackAlphaOpacity = 0
    self.proLbArr = {}
    self.selectArr = {}
    self.troopNum = 0
    self.selectIndex = 0
    self.selectShipPos = 1
    self.layerNum=layerNum
    self.parent=parent
    return nc
end


function acLhljBoxNavalPortNode:initOtherParams(params)
    self.selectShipPos = params.pos
end


function acLhljBoxNavalPortNode:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local closeFunc = function()
        self:close()
        self.parent:setShipSelSp(self.selectShipPos,false)
    end
    self.vo = acLhljBoxVoApi:getVo()
    self.playerGrowCfg = acLhljBoxVoApi:getGrowCfg()

    self.troopNum = self.playerGrowCfg.troopNums[self.vo.level]
    -- self.propList = {
    --     {{tag=1},{tag=2},{tag=3},{tag=4}},
    --     {{tag=5},{tag=6},{tag=7},{tag=8}},
    --     {{tag=9},{tag=10},{tag=11},{tag=12}},
    -- }

    self.propList = acLhljBoxVoApi:getShipList()
    if SizeOfTable(self.propList) > 0 and SizeOfTable(self.propList[1]) > 0 then
        self.selectIndex = tonumber(string.match(self.propList[1][1].troopID, "%d+"))
    end

    local bg = G_addSp(self.bgLayer,ccp(G_SW / 2,-600),"ac_lhlj_jgxq_bg.png",{anchorCcp=ccp(0.5,0)})
    self.bg = bg
    local tbg = G_addSp(bg,ccp(G_SW / 2,G_getH(bg) - 5),"ac_lhlj_jgxq_titlef.png",{touchNum = 5,callFun = closeFunc,layerNum = self.layerNum,anchorCcp=ccp(0.5,1)})

    local title = G_addWrapLb(tbg,getCenterPoint(tbg),getlocal("ac_lhlj_jgxq_title"),G_getLS(20,18),100, {fColor = ccc3(246,239,209),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    local close = G_addSp(tbg,ccp(153,G_getH(tbg) - 9),"ac_lhlj_jgxq_arrow.png",{anchorCcp=ccp(0,1)})

    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(548,325),nil)
    self.tv:setPosition(ccp(33,135))
    -- self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    bg:addChild(self.tv,1)


    --遮罩 防止点穿
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_SW,1136))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topForbidSp:setAnchorPoint(ccp(0,1))
    topForbidSp:setPosition(ccp(0,33))
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)


    local topForbidSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp1:setContentSize(CCSizeMake(G_SW,1136))
    topForbidSp1:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topForbidSp1:setAnchorPoint(ccp(0,0))
    topForbidSp1:setPosition(ccp(0,325 + 135))
    topForbidSp1:setVisible(false)
    self.bgLayer:addChild(topForbidSp1)

    local arr2 = {342,368}
    local saveFunc = function()
        if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and G_table_contains(arr2,crazyTankGuideMgr.curStep))then
            crazyTankGuideMgr:hidingGuild()
        end
        self:useShipHandle()
    end
    local save = G_addSp(self.bg,ccp(G_SW /2,22),"ac_lhlj_btn_yellow.png",{clickWait = true,scale = 0.8,callFun = saveFunc,layerNum = self.layerNum + 1,anchorCcp=ccp(0.5,0)})
    local Stitle = G_addWrapLb(save,getCenterPoint(save),getlocal("alliance_war_battle_btn"),G_getLS(24,22),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    self:initProNode()
    self:showNodeAni()
    self:updateView()
    self:initEquipList()

    if not crazyTankGuideMgr:checkGuide(341) then 
        crazyTankGuideMgr:showGuide(341)
    else
        if not crazyTankGuideMgr:checkGuide(367) then 
            crazyTankGuideMgr:showGuide(367)
        end
    end
end


function acLhljBoxNavalPortNode:initEquipList()
    local editShip = function(t1,t2,tag)
        if not acLhljBoxVoApi:checkFuncOpen(tag + 17) then  -- +17 是因为配置里是从18开始的 没有别的意义
            do return end
        end
        self.selectShipPos = tag
        self:updateView()
        self.parent:setShipSelSp(tag,true)
    end
     --装备列表
     local equipCfg = acLhljBoxCfg.equipCfg 
     for k,v in pairs(equipCfg) do
         if k <= 6 then
            local y = G_SH - v.pos.y
            local size = v.isHM and CCSizeMake(311, 77) or CCSizeMake(154, 77)
            local node = G_addNode(self.bgLayer,ccp(v.pos.x,G_isIPad(y + 160,y)),{size = size, anchorCcp = ccp(0.5,0.5)})
            local eq_bg = G_addSp(node,getCenterPoint(node),v.unLockImg,{touchNum = 5,opacity = 0,tag = tonumber(k),layerNum = self.layerNum,callFun = editShip,anchorCcp = ccp(0.5,0.5)})
         end
     end
end

function acLhljBoxNavalPortNode:initProNode()
    local nf = G_addSp(self.bg,ccp(24,74),"ac_lhlj_jg_numf.png",{anchorCcp=ccp(0,0)})
    self.sliderLb = G_addLb(nf,getCenterPoint(nf),1000,20,{anchorCcp = ccp(0.5,0.5)})

    local slidFunc = function (count)
        if self.selectShipPos ~= nil then
            self.sliderLb:setString(count)
        end
    end
    local params = {
        bgFile = "ac_lhlj_pro1.png",
        progressFile = "ac_lhlj_pro2.png",
        thumbFile = "ac_lhlj_slider_hk.png",
        addSp = "ac_lhlj_prop_add.png",
        minusSp = "ac_lhlj_prop_sub.png",
        anchorCcp = ccp(0.5, 0.5),
        minValue = 1, 
        maxValue = 100, 
        startValue = 1, 
        priority = -(self.layerNum - 1) * 20 - 5, 
        -- scale = 0.95,
        hideBtn = true,
    }
    local sliderBg,slider,sp_pro = G_addSlider(self.bg, ccp(363.5, 93),slidFunc , params)
    self.slider = slider
    sp_pro:setPositionX(sp_pro:getPositionX() + 1.5)
end

function acLhljBoxNavalPortNode:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.propList) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(548,122)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData = self.propList[idx+1]
        local mw = 131
        local mid = 8
        local nodeH = 122
        local sc = mw / 2
        if cellData then
            local function cellClick(t1,t2,tag)
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
                    do return end
                end
                local arr = {341,367}
                if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and G_table_contains(arr,crazyTankGuideMgr.curStep))then
                    crazyTankGuideMgr:toNextStep()
                end
                if self.selectIndex == tag then
                    return
                end
                self.selectIndex = tag
                self:updateView()
            end 

            local function cellInfo(t1,t2,tag)
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
                    do return end
                end
                local troopID = self.selectArr[tag].value.troopID
                local params = {
                    data = acLhljBoxVoApi:getShipDetailData(troopID),
                    pos = 1,
                    isShip = true,
                }
                acLhljBoxVoApi:showEquipDetailSD(self.layerNum,params)
            end 
            for key, value in pairs(cellData) do
                local x = (key - 1) * (mw + mid) + sc
                local node = G_addNode(cell,ccp(x,nodeH),{childNum = 1,size = CCSizeMake(mw, nodeH), anchorCcp = ccp(0.5,1)})
                local eq_pic = acLhljBoxVoApi:getEquipInfoBg(value.cfg.quality)
                local eq_f = G_addSp(node,ccp(G_getW(node) / 2,nodeH),eq_pic,{scale = 0.48,anchorCcp = ccp(0.5,1)})
                
                local icon_pic = acLhljBoxVoApi:getShipInfoPic(value.troopID)
                local eqIcon = G_addSp(eq_f,ccp(G_getW(eq_f) / 2,G_getH(eq_f) / 2),icon_pic,{anchorCcp = ccp(0.5,0.5)})
                
                local name_bg = G_addSp(node,ccp(G_getW(node) / 2,nodeH - 86),"ac_lhlj_jglb_namef.png",{anchorCcp = ccp(0.5,1)})
                
                local lv_bg = G_addSp(name_bg,ccp(G_getW(name_bg),G_getH(name_bg)),"ac_lhlj_naval_lbg.png",{anchorCcp = ccp(1,0)})
                
                local lv_lb = G_addBMLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),value.num, G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(0.5, 0.5)})
                
                local tag = tonumber(string.match(value.troopID, "%d+"))
                local namestr = acLhljBoxVoApi:getShipName(value.troopID)
                -- namestr = value.troopID
                local name = G_addWrapLb(name_bg,getCenterPoint(name_bg),namestr,G_getLS(18,16),G_getW(name_bg), {fColor = ccc3(36,152,192),anchorCcp=ccp(0.5,0.5), lbType="center"})
                local sel = G_addSp(node,ccp(G_getW(node) / 2,nodeH + 9),"ac_lhlj_jgxq_sel.png",{opacity = 0,scale = 1,layerNum = self.layerNum,tag = tag,callFun = cellClick,anchorCcp = ccp(0.5,1)})
                local tips_btn = G_addSp(node,ccp(3,nodeH -2),"ac_lhlj_btn_tips.png",{layerNum = self.layerNum,tag = tag,callFun = cellInfo,anchorCcp = ccp(0,1)})
                
                self.selectArr[tag] = {sel = sel,value = value}
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
        
    end
end

function acLhljBoxNavalPortNode:showNodeAni()
    local move = CCMoveTo:create(0.3,ccp(G_SW /2,0))
    local seq = G_getActionSequence({move})
    self.bg:runAction(seq)
end

function acLhljBoxNavalPortNode:updateView()
    if SizeOfTable(self.selectArr) == 0 then
        return 
    end
    for key, value in pairs(self.selectArr) do
        value.sel:setOpacity(key == self.selectIndex and 255 or 0)
    end
    local data = self.selectArr[self.selectIndex].value
    if not data then return end
    local troopNum = data.num
    local shipData = self.vo.used["s" ..self.selectShipPos]
    if shipData then
        if data.troopID == shipData[1] then
            troopNum = troopNum + shipData[3]
        end
    end
    troopNum = troopNum > self.troopNum and self.troopNum or troopNum

    self.slider:setMaximumValue(troopNum)
    self.slider:setValue(troopNum)
end


function acLhljBoxNavalPortNode:useShipHandle(callback)
    local data = self.selectArr[self.selectIndex]
    local num = tonumber(self.sliderLb:getString())
    if num <= 0 or self.selectIndex == 0 or not data then
        G_showTipsDialog(getlocal("ac_lhlj_useShip_tips"))
        do return end
    end
    local params = {eid = self.selectShipPos,tid = data.value.troopID,num = num}

    acLhljBoxVoApi:sockRequest("equip.useShip", params, function (data)
        eventDispatcher:dispatchEvent("LhljBox.message",{type = "equip.useShip",index = self.selectShipPos})
        
        if callback and type(callback) == "function" then
            callback()
        end
        G_showTipsDialog(getlocal("alliance_successfulOperation"))
        self.parent:setShipSelSp(self.selectShipPos,false)
        self:close()
    end)
end


function acLhljBoxNavalPortNode:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




