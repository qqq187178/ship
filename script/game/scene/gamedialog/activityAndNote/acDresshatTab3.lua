acDresshatTab3=commonDialog:new()

function acDresshatTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acDresshatTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acDresshatTab3:updateUI()
    local acVo = acDresshatVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local acVo=acDresshatVoApi:getAcVo()
            self.s1Lb:setString(acVo.s)
        end
    end
end

function acDresshatTab3:initTableView()
    local acVo=acDresshatVoApi:getAcVo()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acDresshat_listbg.png",CCRect(17,17,80,80),function()end)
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

    local s1Sp=CCSprite:createWithSpriteFrameName("acDresshat_point.png")
    s1Sp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(s1Sp)
    s1Sp:setPosition(ccp(100,G_VisibleSizeHeight-197))
    s1Sp:setScale(0.8)

    local s1Lb=GetTTFLabel(acVo.s,22)
    s1Lb:setAnchorPoint(ccp(0, 0.5))
    s1Lb:setPosition(ccp(100+5, G_VisibleSizeHeight-197))
    self.bgLayer:addChild(s1Lb)
    self.s1Lb = s1Lb

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-230-30),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acDresshatTab3:eventHandler(handler,fn,idx,cel)
    self.cellHeght = 160
    if G_isLongLanguage()==true then
        self.cellHeght = 250
    end
    local acVo=acDresshatVoApi:getAcVo()
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(acVo.shopList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acDresshat_listbg.png",CCRect(17,17,80,80),function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-15))
        backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

        local acVo=acDresshatVoApi:getAcVo()
        local cfg=acVo.shopList[idx+1]
        -- local zheNum=cfg.zheNum
        local curCostNum=cfg.price
        -- local preCostNum=cfg.proPrice
        local hasCostNum=acVo.s
        local curBuyNum=0
        local maxBuyNum=cfg.limit
        local award = FormatItem(cfg.reward)[1]
        local nameStr=award.name
        if acVo.shop and acVo.shop[idx+1] then
            curBuyNum=acVo.shop[idx+1]
        end

        -- local hotIcon = CCSprite:createWithSpriteFrameName("acCollect_zhe.png")
        -- hotIcon:setAnchorPoint(ccp(0,1))
        -- hotIcon:setScaleX(-1)
        -- hotIcon:setPosition(ccp(hotIcon:getContentSize().width,backSprie:getContentSize().height))
        -- backSprie:addChild(hotIcon,10)

        -- local hotLab=GetTTFLabel(getlocal("ac_Collect_tab2_zhe",{zheNum}),25)
        -- hotLab:setAnchorPoint(ccp(0,1))
        -- hotLab:setPosition(ccp(hotIcon:getContentSize().width-5,hotIcon:getContentSize().height-10))
        -- hotIcon:addChild(hotLab,1)
        -- hotLab:setScaleX(-1)
        -- hotLab:setColor(G_ColorYellow)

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
        -- local limitLb=GetTTFLabel(getlocal("ac_rewardTask_tab2_dui_desc",{exchangeNum}),fontSize)
        -- limitLb:setAnchorPoint(ccp(0,0.5))
        -- limitLb:setPosition(ccp(nameLb:getPositionX(),self.cellHeght/2-35))
        -- backSprie:addChild(limitLb)

        local descLb=GetTTFLabelWrap(getlocal(award.desc),fontSize-2,CCSizeMake(310,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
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
        -- end
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(20,self.cellHeght*0.5-15)
        backSprie:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        if award.type == "p" then
            G_showPropDetail2(award.key,icon,nil,nil,self.layerNum,88,0)
        end

        local goldSp = CCSprite:createWithSpriteFrameName("acDresshat_point.png")
        goldSp:setScale(0.8)
        goldSp:setAnchorPoint(ccp(1,0.5))
        goldSp:setPosition(ccp(505,110-10))
        backSprie:addChild(goldSp)

        local priceLb2=GetTTFLabel(cfg.price,20)
        priceLb2:setAnchorPoint(ccp(0,0.5))
        priceLb2:setPosition(ccp(505,110-10))
        backSprie:addChild(priceLb2)

        if hasCostNum<curCostNum then
            priceLb2:setColor(G_ColorRed)
        else
            priceLb2:setColor(G_ColorYellow)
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
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.dresshat then
                        local acVo=acDresshatVoApi:getAcVo()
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
                        G_showRewardTip(award,true)
                        acDresshatVoApi:updata(sData.data.dresshat)
                        self:updateUI()
                    end
                end
                socketHelper:dresshat_exchange(tag,useNum,realSwitchSubTab)
            end
            -- smallDialog:new():initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),duihuan,getlocal("dialog_title_prompt"),getlocal("activity_dresshat_left"),nil,self.layerNum+1)
            local maxNum = math.min(exchangeNum,math.floor(hasCostNum/curCostNum))
            -- smallDialog:showUsePropsDialog2("TankInforPanel.png",CCSizeMake(550,550),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,award,duihuan,maxNum,true,"activity_dresshat_need_point",curCostNum)
            local cost = {pic="acDresshat_point.png",num=curCostNum}
            G_showSelectNumNewSDQuick(self.layerNum+1,duihuan,award,maxNum,cost,0.7)
        end
        local buyItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",onClick,idx+1,getlocal("code_gift"),25)
        buyItem:setScale(0.8)
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,40))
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

function acDresshatTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end