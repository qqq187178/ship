acGoodsproceTab2=commonDialog:new()

function acGoodsproceTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.scoreLbs = {}

    return nc
end 

function acGoodsproceTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acGoodsproceTab2:updateUI()
    local acVo = acGoodsproceVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local acVo=acGoodsproceVoApi:getAcVo()
           
            for k,v in pairs(acVo.scoreItem) do
                self.scoreLbs[k]:setString(acVo[v])
            end
        end
    end
end

function acGoodsproceTab2:initTableView()
    local acVo=acGoodsproceVoApi:getAcVo()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acGoodsproce_upBg.png",CCRect(15, 15, 20, 20),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,80))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 180))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
    backSprie:setIsSallow(true)
    self.bgLayer:addChild(backSprie)
    backSprie:setOpacity(0)

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topBg:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(500,70)
    topBg:setContentSize(rect)
    topBg:setOpacity(0)
    topBg:setAnchorPoint(ccp(0,0))
    topBg:setPosition(ccp(0,G_VisibleSizeHeight-70))
    self.bgLayer:addChild(topBg)

    local upBg = CCSprite:createWithSpriteFrameName("acGoodsproce_upBg.png")
    upBg:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(upBg)
    upBg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90+3))

    local acVo = acGoodsproceVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel") .. "\n" ..timeStr, 22)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 137-5))-- - yPosOffset / 4))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_PropertyColor26)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(560, 75), getlocal("activity_goodsproce_desc2"), 20, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(38, G_VisibleSizeHeight - 255))-- - yPosOffset / 4))
    -- desTv:setAnchorPoint(ccp(0,0.5))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(5)
    -- desLabel:setColor(G_PropertyColor26)
    -- desLabel:setFontSize(20)

    local icons={"a1","a2","a3","a4"}
    local colors = {G_PropertyColor18,G_PropertyColor19,G_PropertyColor20,G_PropertyColor21}
    for k,v in pairs(acVo.scoreItem) do
        local s1Sp=CCSprite:createWithSpriteFrameName("acGoodsproce_".. icons[tonumber(string.sub(v,string.len(v)))] ..".png")
        s1Sp:setAnchorPoint(ccp(1,0.5))
        self.bgLayer:addChild(s1Sp)
        s1Sp:setPosition(ccp(140+(k-1)*170,G_VisibleSizeHeight-308))
        s1Sp:setScale(0.5)

        local scoreLb = GetTTFLabel(acVo[v], 22)
        scoreLb:setAnchorPoint(ccp(0, 0.5))
        scoreLb:setColor(colors[tonumber(string.sub(v,string.len(v)))])
        self.bgLayer:addChild(scoreLb)
        scoreLb:setPosition(ccp(140+(k-1)*170, G_VisibleSizeHeight-308))
        self.scoreLbs[k] = scoreLb
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-340-30+10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35-10))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acGoodsproceTab2:eventHandler(handler,fn,idx,cel)
    self.cellHeght = 160
    if G_isLongLanguage()==true then
        self.cellHeght = 250
    end
    local acVo=acGoodsproceVoApi:getAcVo()
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(acVo.shopList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png", CCRect(20, 20, 10, 10),function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-15))
        backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

        local keys={"goodsproce_a1","goodsproce_a2","goodsproce_a3","goodsproce_a4"}
        local picNames={"acGoodsproce_a1","acGoodsproce_a2","acGoodsproce_a3","acGoodsproce_a4"}

        local acVo=acGoodsproceVoApi:getAcVo()
        local cfg=acVo.shopList[idx+1]
        local curCostNum=cfg.price
        local hasCostNum=acVo[keys[cfg.type]]
        local curBuyNum=0
        local maxBuyNum=cfg.limit
        local award = FormatItem(cfg.reward)[1]
        local nameStr=award.name
        if acVo.shop and acVo.shop[idx+1] then
            curBuyNum=acVo.shop[idx+1]
        end

        local fontSize = 22
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
            fontSize = 18
        end
        local nameLb=GetTTFLabelWrap(nameStr.."(".. curBuyNum .. "/" .. maxBuyNum ..")",G_t4,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0,0.5))
        -- nameLb:setColor(G_ColorGreen)
        nameLb:setPosition(ccp(140,self.cellHeght-50))
        backSprie:addChild(nameLb)

        local exchangeNum = maxBuyNum-curBuyNum
        if exchangeNum < 0 then
            exchangeNum = 0
        end

        local descLb=GetTTFLabelWrap(getlocal(award.desc),fontSize-2,CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(ccp(nameLb:getPositionX(),self.cellHeght-70-10))
        backSprie:addChild(descLb)

        local icon,iconScale
        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        icon,iconScale=G_getItemIcon(award,100,true,self.layerNum,checkTvScroll)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(20,self.cellHeght*0.5-15+5)
        backSprie:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        G_showPropDetail2(award.key,icon,nil,nil,self.layerNum,88,0)

        local goldSp = CCSprite:createWithSpriteFrameName(picNames[cfg.type]..".png")
        goldSp:setScale(0.5)
        goldSp:setAnchorPoint(ccp(1,0.5))
        goldSp:setPosition(ccp(505,110-10))
        backSprie:addChild(goldSp)

        local priceLb2=GetTTFLabel(cfg.price,20)
        priceLb2:setAnchorPoint(ccp(0,0.5))
        priceLb2:setPosition(ccp(505,110-10))
        backSprie:addChild(priceLb2)

        if hasCostNum<curCostNum then
            priceLb2:setColor(G_notOwnedColor)
        else
            priceLb2:setColor(G_textColor)
        end

        local function onClick(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end 
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
            end

            local function duihuan(useNum)
                -- local useNum = 1
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.goodsproce then
                        local acVo=acGoodsproceVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.goodsproce)
                        local cfg=acVo.shopList[idx+1]
                        local award = FormatItem(cfg.reward,true)
                        for k,v in pairs(award) do
                            v.num=v.num*useNum
                            if award.type=="h" then
                                heroVoApi:addSoul(v.key,v.num)
                            else
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                            end
                        end
                        acGoodsproceVoApi:daDian(idx+7)
                        G_showRewardTip(award,true)
                        -- acGoodsproceVoApi:updata(sData.data.goodsproce)
                        self:updateUI()
                    end
                end
                socketHelper:goodsproce_exchange(tag,useNum,realSwitchSubTab)
            end
            -- smallDialog:new():initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),duihuan,getlocal("dialog_title_prompt"),getlocal("activity_goodsproce_left"),nil,self.layerNum+1)
            local maxNum = math.min(exchangeNum,math.floor(hasCostNum/curCostNum))
            smallDialog:showUsePropsDialog2("TankInforPanel.png",CCSizeMake(550,550),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,award,duihuan,maxNum,true,"activity_goodsproce_need_point"..cfg.type,curCostNum)
        end
        local buyItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",onClick,idx+1,getlocal("code_gift"),25)
        buyItem:setScale(0.8)
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,40+5))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(buyBtn)

        if exchangeNum<1 or hasCostNum<curCostNum then
            buyItem:setEnabled(false)
        else
            buyItem:setEnabled(true)
        end

        cell:addChild(backSprie,1)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acGoodsproceTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end