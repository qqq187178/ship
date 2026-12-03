-- 军旅兑换 第二个页签
acJldhTab2=commonDialog:new()

function acJldhTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.selectFurnKey = nil
    self.selectFurnID = nil

    G_ap("public/dormitory/dormitoryImage")
    -- G_ap("public/dormitory/dormitoryImage2")

    return nc
end

function acJldhTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    
    self:initTableView()

    return self.bgLayer
end

function acJldhTab2:initTableView()

    -- 当前选择的橙色家具
    local furnVo = acJldhVoApi:getTempSelect()
    if furnVo then
        self.selectFurnKey = furnVo.FID
        self.selectFurnID = furnVo.id
    end

    -- 背景图
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acJldh/ac_jldh_tab2Bg.jpg", ccp(G_SW/2, G_SH-375), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- self:refreshContent()
end

function acJldhTab2:refreshContent()
    if self.contentSp then
        self.contentSp:removeFromParentAndCleanup(true)
        self.contentSp = nil
    end

    self.contentSp = G_addSp_noPlist(self.bgLayer, "public/acJldh/ac_jldh_tab2Bg.jpg", ccp(G_SW/2, G_SH-375), {anchorCcp=ccp(0.5, 1), childNum=2})
    local bgW = G_getW(self.contentSp)
    local bgH = G_getH(self.contentSp)

    local costResInfo, getDormProp, costDormProp = acJldhVoApi:getExchangeInfo(self.selectFurnKey)
    
    local ln = acJldhVoApi:getLeftExchangeNum()
    local costItemY = bgH-355
    local getItemY = bgH-127

    -- 道具底框
    local function showSelectFurn()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if dormitoryVoApi:isOpen() == false then
            G_showTipsDialog(getlocal("backstage180"))
            do return end
        end

        -- 剩余兑换次数为零
        local ln = acJldhVoApi:getLeftExchangeNum()
        if ln <= 0 then
            G_showTipsDialog(getlocal("backstage30815"))
            do return end
        end

        local function selectCallBack(furnId) -- 家具唯一id
            local furnVo = dormitoryVoApi:getFurnVoById(furnId)
            acJldhVoApi:setTempSelect(furnId)

            self.selectFurnKey = furnVo.FID
            self.selectFurnID = furnVo.id

            self:refreshContent()
        end
        -- 选择家具界面
        local furnVo = acJldhVoApi:getTempSelect()
        local curSelectID = nil
        if furnVo then
            curSelectID = furnVo.id
        end

        acJldhVoApi:showSelectFurnSD(self.layerNum+1, curSelectID, selectCallBack)
    end
    local itemFrame = G_addSp(self.contentSp, ccp(bgW/2, bgH-358), "iconBg_blue.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=showSelectFurn})
    local addSp = G_addSp(itemFrame, getCenterPoint(itemFrame), "ac_jldh_btnPlus.png", {anchorCcp=ccp(0.5,0.5), childNum=0})
    if costDormProp then
        G_addItem(itemFrame, self.layerNum, getCenterPoint(itemFrame), 100, costDormProp, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=1})    
    end

    -- 箭头
    local arrowSp = G_addSp(self.contentSp, ccp(bgW/2, itemFrame:getPositionY()+G_getH(itemFrame)/2+30), "ac_jldh_arrow.png", {anchorCcp=ccp(0.5,0), childNum=1})

    -- 可以获得的红色家具
    if getDormProp then
        G_addItem(self.contentSp, self.layerNum, ccp(bgW/2, getItemY), 100, getDormProp, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=1})    
    end

    -- 剩余可兑换数量
    G_addWrapLb(self.contentSp, ccp(itemFrame:getPositionX(),itemFrame:getPositionY()-G_getW(itemFrame)/2-20), getlocal("ac_activeShop_limitLb1",{ln, acJldhVoApi:getCfg("exchangeLimit")}), G_getLS(20,16), G_SW-20, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center"})
    
    -- 兑换按钮
    local function exchangeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)


        -- 剩余兑换次数不足
        local ln = acJldhVoApi:getLeftExchangeNum()
        if ln <= 0 then
            G_showTipsDialog(getlocal("backstage30815"))
            do return end
        end

        -- 没选
        if self.selectFurnKey == nil then
            G_showTipsDialog(getlocal("task_tab3_fb_lab9"))
            do return end
        end

        -- 消耗物品数量是否足够
        local costInfo, getDormProp = acJldhVoApi:getExchangeInfo(self.selectFurnKey)
        local isEnough = true

        for k, v in pairs(costInfo) do
            if v.type == "u" then
                local ownNum = playerVoApi:getResByType(v.key)
                if ownNum < v.num then
                    isEnough = false
                    do break end
                end
            end
        end

        if isEnough == false then
            G_showTipsDialog(getlocal("notenoughprop"))
            do return end
        else
            local function exchangeCallBack()
                -- 刷新消耗资源数量
                for k, v in pairs(costInfo) do
                    playerVoApi:useResNum(v.key, v.num)
                end

                acJldhVoApi:setTempSelect()
                self.selectFurnKey = nil
                self.selectFurnID = nil
                self:refreshContent()
            end
            -- 兑换
            acJldhVoApi:requestExchange_tab2(exchangeCallBack, self.selectFurnKey, self.selectFurnID)
        end
    end
    -- 兑换按钮
    local btn_exchange = G_addBtn(self.contentSp, self.layerNum, ccp(bgW/2, bgH-650), getlocal("code_gift"), "newUI_btn8.png", "newUI_btn8.png", exchangeFunc, {touchNum=3, childNum=3,anchorCcp=ccp(0.5, 0.5)})
    local leftLightSp = G_addSp(self.contentSp, ccp(200, getItemY),"ac_jldh_lightL.png",{anchorCcp=ccp(1,0.5), noTouch=true})
    local rightLightSp = G_addSp(self.contentSp, ccp(G_getW(self.contentSp)-200, getItemY),"ac_jldh_lightR.png",{anchorCcp=ccp(0,0.5), noTouch=true})

    if self.selectFurnKey == nil then
        self:playEmptyEff(getItemY, leftLightSp, rightLightSp)
        leftLightSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeIn:create(0.4), CCDelayTime:create(0.1), CCFadeOut:create(0.4)})))
        rightLightSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeIn:create(0.4), CCDelayTime:create(0.1), CCFadeOut:create(0.4)})))
        
        do return end
    else
        leftLightSp:setOpacity(255)
        leftLightSp:stopAllActions()
        rightLightSp:setOpacity(255)
        rightLightSp:stopAllActions()
    end
    -- 其他消耗展示
    local nodew = 0
    local costNode=CCNode:create()
    costNode:setAnchorPoint(ccp(0.5, 0.5))
    costNode:setPosition(ccp(G_getW(btn_exchange)/2, G_getH(btn_exchange)+25))
    btn_exchange:addChild(costNode, 1)

    local isEnough = true
    local iconSize = 40

    for k, v in pairs(costResInfo) do

        local coinIcon = G_getItemIcon(v, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        coinIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        coinIcon:setAnchorPoint(ccp(0, 0.5))
        coinIcon:setPosition(nodew, 0)
        costNode:addChild(coinIcon, 1)
        nodew = nodew + iconSize + 5

        local priceLb = G_addLb(costNode, ccp(nodew, 0), FormatNumber(v.num), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        local interval = 50
        if k == #costResInfo then
            interval = 0
        end
        nodew = nodew + G_getW(priceLb) + interval
        if v.type == "u" then
            local ownNum = playerVoApi:getResByType(v.key)
            if ownNum < v.num then
                isEnough = false
                priceLb:setColor(G_ColorRed)
            end
        end
    end

    if ln <= 0 or isEnough == false then
        btn_exchange:setEnabled(false)
    end

    costNode:setContentSize(CCSizeMake(nodew,1))
end

-- 选择兑换的红色家具为空的情况下轮播展示的图标切换动画
function acJldhTab2:playEmptyEff(effNodeY)
    if self.contentSp and G_isNull(self.contentSp) == false then
        local showFurnTb = dormitoryVoApi:getAllFragmentByQuality(6) -- 所有的红色家具
        local function showIconAction(itemIdx)

            local itemKey = showFurnTb[itemIdx]
            local name,iconPic,desc,id,index,eType,equipId,iconbgPic = getItem(itemKey, "dmt")
            local icon, iconBg, fragTagSp, shipTagSp
    
            -- 图标
            local icon = G_addSp(self.contentSp, ccp(G_getW(self.contentSp)/2, effNodeY),iconPic,{anchorCcp=ccp(0.5,0.5), noTouch=true})
            -- 背景
            local iconBg = G_addSp(icon,getCenterPoint(icon),iconbgPic,{anchorCcp=ccp(0.5,0.5), noTouch=true, childNum=-1})
            -- 碎片角标
            fragTagSp = G_addSp(icon,ccp(15,G_getH(icon)-15),"sign1_prop_fragment.png",{anchorCcp=ccp(0.5,0.5)})
            -- 船的角标
            local targetCfg = dormitoryCfg.furniture[dormitoryCfg.fragmentList[itemKey].targetID]
            if targetCfg.shipType then
                shipTagSp = G_addSp(icon,ccp(15,15),"dormitory_shipType"..targetCfg.shipType..".png",{anchorCcp=ccp(0.5,0.5)})
            end

            local function refreshNewItem()
                if icon then
                    icon:removeFromParentAndCleanup(true)
                    icon = nil
                end
                local nextShowIdx = itemIdx + 1
                if nextShowIdx >= #showFurnTb then
                    nextShowIdx = 1
                end
                showIconAction(nextShowIdx)
            end
            icon:runAction(G_getActionSequence({CCFadeIn:create(0.5), CCDelayTime:create(0.5), CCFadeOut:create(0.2), CCCallFunc:create(refreshNewItem)}))
            if shipTagSp then
                shipTagSp:runAction(G_getActionSequence({CCFadeIn:create(0.5), CCDelayTime:create(0.5), CCFadeOut:create(0.2)}))
            end            
        end
        local showIdx = 1
        showIconAction(showIdx)
    end
end


function acJldhTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        self:refreshContent()
    end
end

function acJldhTab2:dispose()
    G_rp("public/dormitory/dormitoryImage")
    -- G_rp("public/dormitory/dormitoryImage2")
    G_rj("public/acJldh/ac_jldh_tab2Bg.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end