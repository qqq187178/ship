require "luascript/script/componet/tankInfoDialog"
-- 天梯科技 选船弹板
warTechSelectShipSD=newSmallDialog:new()

function warTechSelectShipSD:new(needExpProp, seletCallBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.needExpProp = needExpProp
    nc.expKey = needExpProp.key
    nc.needExpNum = needExpProp.num
    nc.seletCallBack = seletCallBack
    nc.selectTb = {}

    nc.myTouchSp = nil -- 当前选中的舰船
    nc.keyTable = nil
    nc.shipTable = nil
    nc.oneRowNum = 4
    nc.shipIconTb = {}


	return nc
end

-- 可以以以选择的船的范围
function warTechSelectShipSD:getShipRange()
    local allShips = G_clone(tankVoApi:getAllTanks())
	
    local tankTb = {}

	local tab={}
    local num=0;

    for k,v in pairs(allShips) do
        
        if #tankTb~=0 then
            num=v[1];
            for i,j in pairs(tankTb) do
                if j[1]==k then
                    num=num-j[2]
                end
            end
            if num~=0 then
                tab[k]={num}
            end
        else
            tab[k]=v
        end
    end

	local keyTb={}
    local keyTb2={}
    for k,v in pairs(tab) do
        table.insert(keyTb,{key=k})
    end

    local bcfg=buildingCfg[6]
    local proSid=Split(bcfg.buildPropSids,",")
    local resultType={}
    for kk=1,#proSid do
        if kk%2==0 then
            table.insert(resultType,tonumber(proSid[kk]))
        end
    end
    for kk=1,#playerCfg.addedTanks do
        table.insert(resultType,tonumber(playerCfg.addedTanks[kk]))
    end

    for kk=#resultType,1,-1 do
        for k,v in pairs(keyTb) do
            if tonumber(resultType[kk])==v.key and tab[v.key][1]>0 
            and self.exchangeCfg["a"..v.key] and tab[v.key][1] >= self.exchangeCfg["a"..v.key].needNums then
                local sortId=tonumber(tankCfg[v.key].sortId)
                table.insert(keyTb2,{v,sortId})
            end
        end
    end

    --按sortId排序
    local sortTb=function(a,b)
        return a[2]>b[2]
    end
    table.sort(keyTb2,sortTb)

    local tempTb={}
    for k,v in pairs(keyTb2) do
        table.insert(tempTb,v[1])
    end


    return tempTb,tab
end

function warTechSelectShipSD:initContent()
    self.exchangeCfg = warTechVoApi:getExchangeCfg(self.expKey)

    -- 描述
    self.topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-60), getlocal("warTech_lb_selectDesc1"), G_getLS(20,18), self.dialogWidth - 20, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center"})

    -- 船的展示
    self.keyTable, self.shipTable = self:getShipRange() -- 可以以选择的船的范围
    self:addShipContent()

    -- 滑动条
    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= 0 and self.slider then
            self.slider:setValue(valueNum)
        end
    end

    local function sliderTouch(handler, object)
        if self.myTouchSp ~= nil then
            local shipTag = self.myTouchSp:getTag()

            local minCostNum = self.exchangeCfg["a"..shipTag].needNums
            local getNums = self.exchangeCfg["a"..shipTag].getNums

            local valueNum = tonumber(string.format("%.2f", object:getValue()))
            local count = math.floor(math.ceil(valueNum)/minCostNum) * minCostNum -- 处理成整数倍
            self.selectTb["a"..shipTag] = count
            
            self.sliderLb:setString(count)
            if count >= 0 then
                local selectNumLb = tolua.cast(self.myTouchSp:getChildByTag(1102),"CCLabelTTF")
                if selectNumLb then
                    selectNumLb:setString(getlocal("ac_redbagback_lb3", {count, self.shipTable[shipTag][1]}))
                end
            end

            if self.expNumLb then
                local curAddExp = self:getAddExp()
                self.expNumLb:setString(getlocal("warTech_lb_exchange", {curAddExp, self.needExpNum}))
                self.expNumLb:setColor(curAddExp >= self.needExpNum and G_ColorWhite or G_ColorRed)
            end
            
        end
    end
    local numBkg=nil
    self.slider,self.sliderLb, numBkg=G_GetSlider(self.bgLayer, self.layerNum, 7, ccp(325, 170), 1, 1, sliderTouch, {barPic="newUI_pro2.png", bgPic="newUI_proBkg2.png"})
    
    local function touchNumBg(object, name, tag)
    end
    local contentBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png", touchNumBg)
    contentBg:setAnchorPoint(ccp(0.5,0.5))
    contentBg:setPosition(G_getC(numBkg))
    contentBg:setOpacity(0)
    contentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    numBkg:addChild(contentBg)

    self.slider:setMinimumValue(0)

    if #self.shipTable > 0 then
    else
        self.slider:setMaximumValue(0)
    end
    
    self.slider:setValue(1)

    -- 当前选中的船可兑换的exp值
    local curAddExp = self:getAddExp()
    self.expNumLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, 115), getlocal("warTech_lb_exchange", {curAddExp, self.needExpNum}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.expNumLb:setColor(curAddExp >= self.needExpNum and G_ColorWhite or G_ColorRed)

    -- 选择按钮
    local function sureHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local curAddExp = self:getAddExp()
        if curAddExp < self.needExpNum then
            G_showTipsDialog(getlocal("warTech_lb_tipsExpNotEnough"))
            do return end
        end

        if self.seletCallBack then
            self.seletCallBack(self.selectTb)
        end
        self:close()
    end

    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 50), getlocal("ac_zzft_lb_btnSelect"), G_UI_Btn4, G_UI_Btn4, sureHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=9})
end

-- 计算当前增加的exp值
function warTechSelectShipSD:getAddExp(exceptShipId)
    local addExp = 0
    for k,v in pairs(self.selectTb) do
        if exceptShipId == nil or (exceptShipId ~= nil and k ~= exceptShipId) then
            -- 兑换比例
            local cfgEach = self.exchangeCfg[k]
            local eachAdd = cfgEach.getNums * (v/cfgEach.needNums)
            addExp = addExp + eachAdd
        end
    end
    return addExp
end

--设置对话框里的tableView
function warTechSelectShipSD:addShipContent()
    local bgY = 305
    local bgH = self.dialogHeight - bgY - 105

    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, bgY), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-15, bgH), {anchorCcp=ccp(0.5, 0), childNum=1})

    self.cellWidth = self.dialogWidth
    self.cellHeight = 160
    self.cellNum = SizeOfTable(self.keyTable)
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, bgH-15), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(0, bgY+10))
    self.bgLayer:addChild(self.tv, 2)
    self.tv:setMaxDisToBottomOrTop(80)
    
    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0,bgY+bgH-5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=0, layerNum=self.layerNum, callFun=function()end, touchNum=6, opacity=0})
    G_addScale9Sp(self.bgLayer, ccp(0,bgY + 10), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=0, layerNum=self.layerNum, callFun=function()end, touchNum=6, opacity=0})
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function warTechSelectShipSD:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function touch(object, name, tag)
            
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end

                PlayEffect(audioCfg.mouseClick)
                local touchSp = cell:getChildByTag(tag)
                if touchSp==nil or self.myTouchSp==touchSp then
                    do return end
                end

                local curSelectExp = self:getAddExp("a"..tag)
                if curSelectExp >= self.needExpNum then
                    G_showTipsDialog(getlocal("warTech_lb_tipsExpEnough"))
                    do return end
                end

                self.myTouchSp = touchSp
                
                -- 重置所有船的数量
                if self.shipIconTb then
                    for k, v in pairs(self.shipIconTb) do
                        local selectBorderSp = tolua.cast(v:getChildByTag(1103),"CCSprite")
                        if selectBorderSp then
                            selectBorderSp:setVisible(false)
                        end
                    end
                end

                -- 此船拥有数量
                local hasNum = self.shipTable[tag][1]
                -- local selectNumBg = tolua.cast(touchSp:getChildByTag(1101),"CCSprite")
                local selectNumLb = tolua.cast(touchSp:getChildByTag(1102),"CCLabelTTF")
                local selectBorderSp = tolua.cast(touchSp:getChildByTag(1103),"CCSprite")
                -- if selectBorderSp and selectNumBg then
                if selectBorderSp then
                    selectBorderSp:setVisible(true)
                    -- selectNumBg:setVisible(true)
                end
                -- local shipNumLb = tolua.cast(touchSp:getChildByTag(2),"CCLabelTTF")
                if selectNumLb then

                    local minCostNum = self.exchangeCfg["a"..tag].needNums
                    local getNums = self.exchangeCfg["a"..tag].getNums
                    -- 当前其他船已经选择兑换的经验
                    local curSelectExp = self:getAddExp("a"..tag)
                    local maxExchangeNum = math.min((self.needExpNum-curSelectExp)/(getNums/minCostNum), minCostNum * math.floor(hasNum/minCostNum))

                    -- selectNumLb:setVisible(true)
                    if self.selectTb["a"..tag] and self.selectTb["a"..tag] > 0 then
                        local oldSelectNum = self.selectTb["a"..tag]                        
                        self.slider:setMaximumValue(maxExchangeNum)
                        self.slider:setValue(oldSelectNum)
                    else
                        if minCostNum >= hasNum then
                            selectNumLb:setString(getlocal("ac_redbagback_lb3", {0, hasNum}))
                            self.slider:setMaximumValue(0)
                            self.slider:setValue(0)
                            -- shipNumLb:setString("0") -- 船身上的数字
                        else
                            selectNumLb:setString(getlocal("ac_redbagback_lb3", {maxExchangeNum, hasNum}))
                            self.slider:setMaximumValue(maxExchangeNum)
                            self.slider:setValue(maxExchangeNum)
                            -- local soldierCount = hasNum - maxExchangeNum
                            -- shipNumLb:setString(soldierCount)
                        end
                    end
                end
            end
        end
        
        if self.shipTable ~= nil then

            local iconHeight = 100
            local iconInterval = 20
            local iconBeginX = (self.cellWidth - self.oneRowNum*iconHeight - (self.oneRowNum-1)*iconInterval)/2 + iconHeight/2

            for k=1,self.oneRowNum do

                if self.keyTable[idx*self.oneRowNum+k] then

                    local shipKey = self.keyTable[idx*self.oneRowNum+k].key
                    local sprite = tankVoApi:getFleetPicSp(shipKey,touch,4,nil,nil,nil,nil,{showSkill=1,skillX=29,skillY=iconHeight-65})
                    sprite:setAnchorPoint(ccp(0.5, 0.5))
                    sprite:setTag(shipKey)
                    sprite:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                    sprite:setScale(iconHeight/sprite:getContentSize().height)
                    sprite:setPosition(iconBeginX + (k-1)*(iconHeight+iconInterval), self.cellHeight-35-iconHeight/2)
                    cell:addChild(sprite, 2)
                    self.shipIconTb[shipKey] = sprite

                    local selectBorderSp = CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
                    selectBorderSp:setPosition(getCenterPoint(sprite))
                    selectBorderSp:setTag(1103)
                    selectBorderSp:setVisible(false)
                    sprite:addChild(selectBorderSp,1)

                    local selectNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
                    selectNumBg:setContentSize(CCSizeMake(95,25))
                    selectNumBg:setAnchorPoint(ccp(0.5,0))
                    selectNumBg:setPosition(sprite:getContentSize().width/2,5)
                    selectNumBg:setTag(1101)
                    selectNumBg:setScale(1/sprite:getScale())
                    selectNumBg:setOpacity(100)
                    -- selectNumBg:setVisible(false)
                    sprite:addChild(selectNumBg)

                    local selectNum = self.selectTb["a"..shipKey] or 0
                    local selectNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3", {selectNum, self.shipTable[shipKey][1]}),G_textSize)
                    selectNumLb:setAnchorPoint(ccp(0.5,0.5))
                    selectNumLb:setPosition(selectNumBg:getPositionX(),selectNumBg:getPositionY()+selectNumBg:getContentSize().height*selectNumBg:getScale()/2)
                    selectNumLb:setScale(1/sprite:getScale())
                    selectNumLb:setTag(1102)
                    -- selectNumLb:setVisible(false)
                    sprite:addChild(selectNumLb)

                    -- 名字
                    -- local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[shipKey].name), G_getLS(G_textSize,16), CCSizeMake(G_textSize * 9, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                    -- soldiersLbName:setAnchorPoint(ccp(0.5, 1))
                    -- soldiersLbName:setPosition(sprite:getContentSize().width/2,-5)
                    -- soldiersLbName:setScale(1/sprite:getScale())
                    -- sprite:addChild(soldiersLbName, 2)

                    -- 兑换比例
                    local minCostNum = self.exchangeCfg["a"..shipKey].needNums
                    local getNums = self.exchangeCfg["a"..shipKey].getNums
                    local exchangeRate = G_addWrapLb(sprite, ccp(sprite:getContentSize().width/2, -23), getlocal("warTech_lb_exchangeRate", {getNums, minCostNum}), G_getLS(20,16), 115,{anchorCcp=ccp(0.5,0.5),lbType="center",childNum=2})
                    exchangeRate:setScale(1/sprite:getScale())

                    local function showInfoHandler(hd, fn, idx)
                        if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                            if G_checkClickEnable() == false then
                                do return end
                            else
                                base.setWaitTime = G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            tankInfoDialog:create(nil, shipKey, self.layerNum + 1)
                        end
                    end
                    local tipItem = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor_Down.png", showInfoHandler)
                    tipItem:setScale(0.85/sprite:getScale())
                    tipItem:setAnchorPoint(ccp(0.5, 0.5))
                    tipItem:setPosition(3,sprite:getContentSize().height-3)
                    local tipMenu = CCMenu:createWithItem(tipItem)
                    tipMenu:setPosition(0,0)
                    tipMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                    sprite:addChild(tipMenu, 5)
                end
            end
        end
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function warTechSelectShipSD:disposeOther()
    self.selectTb = {}
    self.myTouchSp = nil
    self.shipTable = nil
end