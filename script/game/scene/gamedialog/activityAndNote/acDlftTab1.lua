-- 点亮飞艇活动 tab1
acDlftTab1=commonDialog:new()

function acDlftTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acDlftTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local itemCfg = acDlftVoApi:getAcCfg("acProp")
    self.itemNeedInfo = FormatItem(itemCfg)[1]

    -- self.picFragmentTb = {}

    self:initTableView()
    
    return self.bgLayer
end

function acDlftTab1:initTableView()
    -- 背景图
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acDlft/ac_dlft_tab1Bkg_v"..(acDlftVoApi:getAcVo().appear or 1)..".jpg", ccp(G_SW/2, G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})
    self.contentBkg = contentBkg
    -- 活动时间、i
    self:addInfoAndTimeLb()
    -- 拼图主体
    local sx = 0
    local sy = -95
    self.fragmentPosTb = {
        -- 1-1 ~ 1-5
        ccp(112.5+sx, 701.5+sy),
        ccp(207.5+sx, 686.5+sy),
        ccp(305.5+sx, 686.5+sy),
        ccp(429.5+sx, 701.5+sy),
        ccp(537.5+sx, 686.5+sy),
        -- 2-1 ~ 2-5
        ccp(97.5+sx, 593.5+sy),
        ccp(208.5+sx, 593.5+sy),
        ccp(335.5+sx, 593.5+sy),
        ccp(429.5+sx, 594.5+sy),
        ccp(523.5+sx, 593.5+sy),
        -- 3-1 ~ 3-5
        ccp(112.5+sx, 483.5+sy),
        ccp(207.5+sx, 483.5+sy),
        ccp(305.5+sx, 483.5+sy),
        ccp(429.5+sx, 483.5+sy),
        ccp(537.5+sx, 482.5+sy),
        -- 4-1 ~ 4-5
        ccp(97.5+sx, 373+sy),
        ccp(208.5+sx, 373+sy),
        ccp(335.5+sx, 373+sy),
        ccp(429.5+sx, 374.5+sy),
        ccp(522.5+sx, 373+sy),
        -- 5-1 ~ 5-5
        ccp(97+sx, 249.5+sy),
        ccp(207.5+sx, 279.5+sy),
        ccp(334.5+sx, 279.5+sy),
        ccp(429.5+sx, 248.5+sy),
        ccp(523.5+sx, 278.5+sy),
        -- 6-1 ~ 6-5
        ccp(112.5+sx, 154.5+sy),
        ccp(207.5+sx, 169.5+sy),
        ccp(305.5+sx, 170.5+sy),
        ccp(430.5+sx, 154.5+sy),
        ccp(537.5+sx, 168.5+sy),

    }
    self:refreshPicShow()
    -- 下面的按钮
    self:refreshBtns()

end

function acDlftTab1:addInfoAndTimeLb()
    local sy=G_SH-165
    local fontSize = G_getLS(20, 18)
    local timeStr1 = acDlftVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 12})
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 5, "ac_dlft_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{},{},{acDlftVoApi:getAcCfg("tipsValue1")}}})
end

function acDlftTab1:refreshPicShow()
    if self.picBg and tolua.cast(self.picBg, "LuaCCScale9Sprite") then
        self.picBg:removeFromParentAndCleanup(true)
        self.picBg = nil
    end
    local picBgW = G_getW(self.contentBkg)
    local picBgH = 670
    local picBg = G_addScale9Sp(self.contentBkg, ccp(G_getW(self.contentBkg)/2, G_getH(self.contentBkg) - 125), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(picBgW, picBgH), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})
    local acVo = acDlftVoApi:getAcVo()
    self.picBg = picBg

    local rowNum = 6
    local columnNum = 5
    local showVersion = acVo.appear or 1
    for i = 1, rowNum, 1 do
        for j = 1, columnNum, 1 do
            local posIndex = (i-1)*columnNum + j
            local picStr = "ac_dlft_v"..showVersion.."_fShow_"..i.."_"..j..".png"
            local iconPos = self.fragmentPosTb[posIndex]

            local fragmentSp = G_addSp(picBg, iconPos, picStr, {anchorCcp=ccp(0.5, 0.5)})
            fragmentSp = fragmentSp
            if acDlftVoApi:checkGetFragment(nil, posIndex) == true then -- 该位置已经点亮了
                fragmentSp:setOpacity(255)
            else
                fragmentSp:setOpacity(0)
            end
        end
    end
end

-- 重置拼图
function acDlftTab1:cleanPic()
    -- local picTotalNum = acDlftVoApi:getAcCfg("fragments")
    -- for i = 1, picTotalNum, 1 do
    --     local sp = self.picFragmentTb["pos"..i]
    --     if sp and tolua.cast(sp, "LuaCCSprite") then
    --         sp:setOpacity(0)
    --     end
    -- end
end

function acDlftTab1:refreshBtns()
    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    local btnBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "ac_dlft_bottomBkg.png", CCRect(110,52,1,1), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0, 0), childNum=3})
    self.btnBg = btnBg
    local btnY1 = 40
    local btnY2 = 30
    local allGet = acDlftVoApi:checkGetFragment(true) -- 是不是获得了全部碎片
    local leftNum = acDlftVoApi:getAcItemNum(self.itemNeedInfo.type, self.itemNeedInfo.key) -- 剩余活动道具数量
    local needNum = self.itemNeedInfo.num -- 点亮拼图需要消耗的数量
    -- log
    local function btnLogHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 奖励获得记录弹板
        acDlftVoApi:showLogSD(self.layerNum+1)  
    end
    local btnLog = G_addBtn(btnBg, self.layerNum, ccp(55, btnY1), "", "adj_icon_record.png", "adj_icon_record.png", btnLogHandler, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3})
    
    -- 奖励预览
    local function btnPreviewHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 奖励预览弹板
        acDlftVoApi:showRewardPreviewSD(self.layerNum+1)
    end
    local btnLog = G_addBtn(btnBg, self.layerNum, ccp(140, btnY1), "", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", btnPreviewHandler, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3})

    -- 点亮按钮
    local function btnRewardHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        self:lightPic()
    end
    local btnLbStr
    local btnPic1, btnPic2
    if allGet == false then -- 点亮拼图
        btnLbStr = getlocal("ac_dlft_btnLightPic")
        btnPic1, btnPic2 = "newUI_btn1.png", "newUI_btn1.png"
    else -- 领取最终奖励
        btnLbStr = getlocal("daily_scene_get")
        btnPic1, btnPic2 = "newUI_btn2.png", "newUI_btn2.png"
    end
    local btnReward = G_addBtn(btnBg, self.layerNum, ccp(G_getW(self.btnBg)/2, btnY2), btnLbStr, btnPic1, btnPic2, btnRewardHandler, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3})

    local redPointSp = G_addSp(btnReward, ccp(G_getW(btnReward) - 5, G_getH(btnReward) - 5), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), opacity=0})
    if allGet == true or (allGet == false and leftNum > 0) then
        redPointSp:setOpacity(255)
    end

    local itemLeftNode = CCNode:create()
    itemLeftNode:setAnchorPoint(ccp(0.5, 0.5))
    self.btnBg:addChild(itemLeftNode, 2)
    itemLeftNode:setPosition(ccp(G_getW(self.btnBg)/2, 75))


    local nodeW = 0
    local iconSize = 40
    local itemIcon = G_getItemIcon(self.itemNeedInfo, iconSize, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemIcon:setAnchorPoint(ccp(0, 0.5))
    itemIcon:setPosition(ccp(0, 0))
    itemLeftNode:addChild(itemIcon, 1)

    nodeW = nodeW + iconSize
    local numLb = G_addLb(itemLeftNode, ccp(nodeW, 0), (FormatNumber(leftNum)).."/"..needNum, G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
    nodeW = nodeW + G_getW(numLb)
    itemLeftNode:setContentSize(CCSizeMake(nodeW,1))
    -- 字体颜色
    if leftNum >= needNum then
        numLb:setColor(G_ColorGreenNew)
    else
        numLb:setColor(G_ColorRed)
    end

    -- 没点亮全部为止并且没有足够的拼图碎片
    if allGet == false and leftNum < needNum then
        btnReward:setEnabled(false)
    end

    -- 还需要点多少次可以领取大奖
    local picTotalNum = acDlftVoApi:getAcCfg("fragments")
    local cutrLightNum = acDlftVoApi:getLightPicNum()
    local leftNum = picTotalNum - cutrLightNum
    local descStr = getlocal("ac_dlft_lb_rewardGetDesc", {leftNum})
    if leftNum <= 0 then
        descStr = getlocal("ac_dlft_lb_rewardGetDesc1")
        itemLeftNode:setPositionX(999999)
    end
    local descLb = G_addWrapLb(self.btnBg, ccp(G_getW(self.btnBg)/2, G_getH(self.btnBg) + 10), descStr, G_getLS(20, 18), G_getW(self.btnBg) - 20, {anchorCcp=ccp(0.5, 0), lbType="center", childNum = 1, fColor=ccc3(243, 209, 92)})

    -- 礼包购买入口
    local function btnBuyHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 奖励预览弹板
        local function callBack()
            self:updateUI()
        end
        acDlftVoApi:showGiftBuyDialog(self.layerNum+1, callBack)
    end
    local btnPurchase = G_addBtn(btnBg, self.layerNum, ccp(G_getW(btnBg)-60, btnY1), "", "ac_dlft_giftEnterIcon.png", "ac_dlft_giftEnterIcon.png", btnBuyHandler, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3})

end

function acDlftTab1:lightPic()
    local allGet = acDlftVoApi:checkGetFragment(true) -- 是不是获得了全部碎片
    local function reqCallback()
        self:updateUI()
        -- if allGet == true then
        --     self:cleanPic()
        -- end
    end

    if allGet == true then -- 领取大奖
        acDlftVoApi:getSuperReward(reqCallback)
    else -- 点亮拼图
        acDlftVoApi:lightPic(reqCallback)
    end
end

function acDlftTab1:updateUI()
    local acVo = acDlftVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
        else
            if G_checkCanRrefreshAfterRequest(self) == true then
                -- 刷新拼图信息
                self:refreshPicShow()
                -- 刷新按钮以及道具数量信息
                self:refreshBtns()
            end

        end
    end
end

function acDlftTab1:dispose()
    G_rj("public/acDlft/ac_dlft_tab1Bkg.jpg")
    self.tvW = nil
    self.tvH = nil
    self.tv = nil
    self.btnBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
