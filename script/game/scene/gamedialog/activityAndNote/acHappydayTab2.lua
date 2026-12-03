acHappydayTab2=commonDialog:new()

function acHappydayTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acHappydayTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acHappydayTab2:updateUI()
    local acVo = acHappydayVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local acVo=acHappydayVoApi:getAcVo()
            self.s1Lb:setString(acVo.s1)
            self.s2Lb:setString(acVo.s2)
            self.s3Lb:setString(acVo.s3)
        end
    end
end

function acHappydayTab2:initTableView()
    local acVo=acHappydayVoApi:getAcVo()
    local version = acHappydayVoApi:getVersion()
    local pic1 = "acHappyday_B.png"
    local pic2 = "acHappyday_D.png"
    local pic3 = "acHappyday_E.png"
    local backSprieStr = "acHappyday_listBg.png"
    local ccRect = CCRect(15, 15, 20, 20)
    if version>1 then
        pic1 = "acHappyday_tab2_show1_v"..version..".png"
        pic2 = "acHappyday_tab2_show2_v"..version..".png"
        pic3 = "acHappyday_tab2_show3_v"..version..".png"
        backSprieStr = "acBaiji_rankItemBg.png"
        ccRect = CCRect(45, 45, 1, 1)


        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local bigBg=CCSprite:create("public/acHappyday_downBg_v"..version..".jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bigBg:setAnchorPoint(ccp(0.5,0))
        self.bgLayer:addChild(bigBg)
        bigBg:setScaleX(G_VisibleSizeWidth/bigBg:getContentSize().width)
        bigBg:setPosition(ccp(G_VisibleSizeWidth*0.5,0))
    end

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName(backSprieStr,ccRect,function()end)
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

    local s1Sp=CCSprite:createWithSpriteFrameName(pic1)
    s1Sp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(s1Sp)
    s1Sp:setPosition(ccp(158,G_VisibleSizeHeight-197))
    s1Sp:setScale(0.5)

    local s1Lb=GetTTFLabel(acVo.s1,22)
    s1Lb:setAnchorPoint(ccp(0, 0.5))
    s1Lb:setPosition(ccp(158, G_VisibleSizeHeight-197))
    self.bgLayer:addChild(s1Lb)
    self.s1Lb = s1Lb

    local s2Sp=CCSprite:createWithSpriteFrameName(pic2)
    s2Sp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(s2Sp)
    s2Sp:setPosition(ccp(288,G_VisibleSizeHeight-197))
    s2Sp:setScale(0.5)

    local s2Lb=GetTTFLabel(acVo.s2,22)
    s2Lb:setAnchorPoint(ccp(0, 0.5))
    s2Lb:setPosition(ccp(288, G_VisibleSizeHeight-197))
    self.bgLayer:addChild(s2Lb)
    self.s2Lb = s2Lb

    local s3Sp=CCSprite:createWithSpriteFrameName(pic3)
    s3Sp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(s3Sp)
    s3Sp:setPosition(ccp(420,G_VisibleSizeHeight-197))
    s3Sp:setScale(0.5)

    local s3Lb=GetTTFLabel(acVo.s3,22)
    s3Lb:setAnchorPoint(ccp(0, 0.5))
    s3Lb:setPosition(ccp(420, G_VisibleSizeHeight-197))
    self.bgLayer:addChild(s3Lb)
    self.s3Lb = s3Lb

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-230-30),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    if version>1 then
        self.tv:setPosition(ccp(20,35))
    end
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acHappydayTab2:eventHandler(handler,fn,idx,cel)
    self.cellHeght = 160
    local version = acHappydayVoApi:getVersion()
    -- if version>1 then
    --     self.cellHeght = 150
    -- end
    local acVo=acHappydayVoApi:getAcVo()
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(acVo.shopList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        if version>1 then
            tmpSize = CCSizeMake(G_VisibleSizeWidth-40,self.cellHeght)
        else
            tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local version = acHappydayVoApi:getVersion()

        local backSprie
        local nameColor = G_ColorWhite
        if version>1 then
            -- backSprieStr = "acHappyday_tab2_titleBg_v2.png"
            -- ccRect = CCRect(45, 45, 1, 1)
            nameColor = G_ColorYellowPro
            backSprie=CCSprite:createWithSpriteFrameName("acHappyday_tab2_titleBg_v2.png")
            backSprie:setPosition(ccp((G_VisibleSizeWidth-40)/2,self.cellHeght/2))

        else
            backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acHappyday_listBg.png",CCRect(15, 15, 20, 20),function () end)
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-10))
            backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
            backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
        end

        -- local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName(backSprieStr,ccRect,function () end)
        -- backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-10))
        
        

        local acVo=acHappydayVoApi:getAcVo()
        local cfg=acVo.shopList[idx+1]
        -- local zheNum=cfg.zheNum
        local curCostNum={cfg.price[1],cfg.price[2],cfg.price[3]}
        -- local preCostNum=cfg.proPrice
        local hasCostNum={acVo.s1,acVo.s2,acVo.s3}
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
        local nameLb=GetTTFLabelWrap(nameStr.."(".. curBuyNum .. "/" .. maxBuyNum ..")",fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setColor(nameColor)
        nameLb:setPosition(ccp(140,self.cellHeght/2+35))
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
        if version>1 then
            descLb:setPosition(ccp(nameLb:getPositionX(),self.cellHeght-70))
        else
            descLb:setPosition(ccp(nameLb:getPositionX(),self.cellHeght-60))
        end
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
        if version>1 then
            icon:setPosition(20,backSprie:getContentSize().height*0.5)
        else
            icon:setPosition(20,self.cellHeght*0.5)
        end
        backSprie:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        G_showPropDetail2(award.key,icon,nil,nil,self.layerNum,88,0)

        local pricePosY = {125,92}
        local icons={"B","D","E"}
        if version>1 then
            icons={1,2,3}
        end
        local priceIdx = 0
        for i=1,3 do
            if(curCostNum[i]>0)then
                priceIdx = priceIdx + 1
                local iconStr = "acHappyday_".. icons[i] ..".png"
                local goldSpScale = 0.4
                if version>1 then
                    iconStr = "acHappyday_tab2_show"..icons[i] .."_v"..version..".png"
                    goldSpScale = 0.3
                end
                local goldSp = CCSprite:createWithSpriteFrameName(iconStr)
                goldSp:setScale(goldSpScale)
                goldSp:setAnchorPoint(ccp(1,0.5))
                goldSp:setPosition(ccp(505,pricePosY[priceIdx]))
                backSprie:addChild(goldSp)

                local priceLb2=GetTTFLabel(cfg.price[i],20)
                priceLb2:setAnchorPoint(ccp(0,0.5))
                priceLb2:setPosition(ccp(505,pricePosY[priceIdx]))
                backSprie:addChild(priceLb2)

                if hasCostNum[i]<curCostNum[i] then
                    priceLb2:setColor(G_ColorRed)
                else
                    priceLb2:setColor(G_ColorYellow)
                end
            end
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
                useNum = 1
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.happyday then
                        local acVo=acHappydayVoApi:getAcVo()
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
                        acHappydayVoApi:updata(sData.data.happyday)
                        acHappydayVoApi:daDian(idx+3)
                        self:updateUI()
                    end
                end
                socketHelper:happyday_shopping(tag,useNum,realSwitchSubTab)
            end
            local str = getlocal("activity_happyday_left")
            if version>1 then
                str = getlocal("activity_happyday_left_v"..version)
            end
            smallDialog:new():initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),duihuan,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
            -- local itemId = award.key
            -- local maxNum = math.min(exchangeNum,math.floor(hasCostNum/curCostNum))
            -- smallDialog:showUsePropsDialog2("TankInforPanel.png",CCSizeMake(550,550),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,award,duihuan,maxNum,true,"ac_jjhd_need_point",curCostNum)
        end
        local btnStr1 = "BtnRechargeSmall.png"
        local btnStr2 = "BtnRechargeSmall_Down.png"
        local btnScale = 0.7
        if version>1 then
            btnStr1 = "ac_common_btn5.png"
            btnStr2 = "ac_common_btn6.png"
            btnScale = 1
        end
        local buyItem = GetButtonItem(btnStr1,btnStr2,btnStr1,onClick,idx+1,getlocal("code_gift"),25)
        buyItem:setScale(btnScale)
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,40))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(buyBtn)

        if exchangeNum<1 or hasCostNum[1]<curCostNum[1] or hasCostNum[2]<curCostNum[2] or hasCostNum[3]<curCostNum[3] then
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

function acHappydayTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end