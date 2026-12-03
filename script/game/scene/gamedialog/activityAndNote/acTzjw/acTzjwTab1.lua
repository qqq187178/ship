--添砖加瓦之页签1，添砖加瓦
acTzjwTab1=commonDialog:new()
function acTzjwTab1:new(parentDialog)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.parentDialog = parentDialog
    self.oldLv = nil
    return nc
end

function acTzjwTab1:initTableView()
    local version = acTzjwVoApi:getVersion( )
    self.version = version
    if(self.bgLayer == nil)then
        return
    end
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setOpacity(0)
    self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(140))
    
    local bigBgStr = "acAnniversary3_big_bg.png"
    local topBgStr = "public/tzjw/ac_tzjw_bigBg2.jpg"
    local exitBtnStr1 = "acAnniversary3_exit1.png"
    local exitBtnStr2 = "acAnniversary3_exit2.png"
    local btnPicStr = "new_info_btn.png"
    local btnPicDownStr = "new_info_btn_down.png"
    local lvBgStr = "ac_tzjw_lvBg.png"
    local lvBgRect = CCRect(68, 60, 1, 1)
    local infoScale = 0.8
    local infoStr = "ac_tzjw_sub1_info"
    local bigBgRect = CCRect(303, 65, 2, 136)
    local barBgStr = "common_bar2.png" -- 进度条底图
    local barStr = "common_bar1.png" -- 进度条
    if version > 1 then
        bigBgStr = "acAnniversary3_big_bg_v"..version..".png"
        topBgStr = "public/tzjw/ac_tzjw_bigBg2_v"..version..".jpg"
        exitBtnStr1 = "acAnniversary3_exit1_v"..version..".png"
        exitBtnStr2 = "acAnniversary3_exit2_v"..version..".png"
        btnPicStr="ai_info.png"
        btnPicDownStr="ai_info_down.png"
        lvBgStr = "ac_tzjw_lvBg_v"..version..".png"
        lvBgRect = CCRect(30, 40, 1, 1)
        infoScale = 1.5
        infoStr = "ac_tzjw_sub1_info_v"..version.."_"
    end
    if version == 3 or version == 4 then
        infoScale = 1
        btnPicStr = "new_info_btn.png"
        bigBgStr = "acAnniversary3_big_bg_v3.png"
        btnPicDownStr = "new_info_btn_down.png"
        exitBtnStr1 = "acAnniversary3_exit1_v3.png"
        exitBtnStr2 = "acAnniversary3_exit1_v3.png"
        barBgStr = "ac_tzjw_proBg_v3.png"
        barStr = "ac_tzjw_pro_v3.png"
        lvBgStr = "ac_tzjw_lvBg_v3.png"
        bigBgRect = CCRect(303, 115, 2, 1)
        lvBgRect = CCRect(300, 40, 1, 1)
        self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(125))
        self.titleLabel:setColor(ccc3(35,35,42))
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.bigBg = LuaCCScale9Sprite:createWithSpriteFrameName(bigBgStr, bigBgRect, function()end)
    self.bigBg:setContentSize(CCSizeMake(610, 810))
    self.bigBg:setAnchorPoint(ccp(0.5, 1))
    self.bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(100)))
    self.bgLayer:addChild(self.bigBg)

    
    local topBg = CCSprite:create(topBgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(self.bigBg:getContentSize().width*0.5, self.bigBg:getContentSize().height-64)
    self.bigBg:addChild(topBg)

    if version > 1 and version == 2 then
        local bgExtend = LuaCCScale9Sprite:createWithSpriteFrameName("ac_tzjw_bgExtend.png", CCRect(6, 5, 1, 1), function()end)
        bgExtend:setContentSize(CCSizeMake(topBg:getContentSize().width, 122))
        bgExtend:setAnchorPoint(ccp(0.5, 1))
        bgExtend:setPosition(ccp(self.bigBg:getContentSize().width*0.5,topBg:getPositionY()-topBg:getContentSize().height))
        self.bigBg:addChild(bgExtend)
    end

    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem(exitBtnStr1, exitBtnStr2, exitBtnStr1, exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    exitBtn:setScale(1.3)
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth - 70, G_VisibleSizeHeight - self:getYPos(135)))
    self.bgLayer:addChild(exitMenu, 1)


    -------------------------------------------------------------------
    local tabLayerW = self.bigBg:getContentSize().width
    local posY = self.bigBg:getPositionY() - 64

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 60,posY - 20), 6, infoStr,{touchNum=5, scale=infoScale, anchorCcp=ccp(1,1),paramTb={{},{},{},{},{},{acTzjwVoApi:getDonateLimit()}},childNum=10,btnPic=btnPicStr,btnPicDown=btnPicDownStr})
    
    posY = posY - 300
    local function showRankDialog(rankData)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjw/acTzjwRankSDialog"
        local td = acTzjwRankSDialog:new()
        td:init(self.layerNum+1,rankData)
    end
    local function clickRank()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local selfAlliance = allianceVoApi:getSelfAlliance()
        if selfAlliance and selfAlliance.aid and selfAlliance.aid>0 then
            acTzjwVoApi:getRankData(showRankDialog)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_tzjw_sub1_tip3"),30)
        end
    end
    local rankItem=GetButtonItem("ac_tzjw_rankIcon.png","ac_tzjw_rankIcon.png","ac_tzjw_rankIcon.png",clickRank)
    rankItem:setAnchorPoint(ccp(0.5,0.5))
    local rankBtn=CCMenu:createWithItem(rankItem)
    rankBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    rankBtn:setPosition(ccp(tabLayerW - 40,posY + 40))
    self.bgLayer:addChild(rankBtn)

    local acVo = acTzjwVoApi:getAcVo()

    local curLv,curExp = acTzjwVoApi:getCurLvAndExp()
    self.oldLv = curLv
    local nextLv = math.min(curLv+1,SizeOfTable(acVo.acCfg.lvRewardList))
    local nextCfg = acVo.acCfg.lvRewardList[nextLv]
    local upNeedExp = nextCfg.exp
    local maxJoinNum = acVo.acCfg.donateLimit
    local joinNum = acVo.joinNum
    self.reTb = FormatItem(nextCfg.reward,nil,true)

    local lvBgW,lvBgH = topBg:getContentSize().width-20,120
    local lvBg=LuaCCScale9Sprite:createWithSpriteFrameName(lvBgStr, lvBgRect,function ( ... ) end)
    lvBgH = lvBg:getContentSize().height
    if version == 3 or version == 4 then
        lvBgH = 100
    end
    posY = posY - lvBgH
    lvBg:setAnchorPoint(ccp(0.5,0))
    lvBg:setContentSize(CCSizeMake(lvBgW,lvBgH))
    lvBg:setPosition(ccp(G_VisibleSizeWidth * 0.5,posY))
    self.bgLayer:addChild(lvBg)

    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    if version>1 then

    else
        local lvBgAcSP = CCSprite:createWithSpriteFrameName("ac_tzjw_lvBg_ac1.png")
        lvBgAcSP:setAnchorPoint(ccp(0.5,0.5))
        lvBgAcSP:setPosition(ccp(G_VisibleSizeWidth * 0.5,lvBg:getPositionY()+lvBgH*0.5))
        self.bgLayer:addChild(lvBgAcSP)
        lvBgAcSP:setTag(51)
        lvBgAcSP:setBlendFunc(blendFunc)
    end

    local lvLbStr = getlocal("ac_tzjw_lv",{nextLv})
    local joinNumLbStr = getlocal("ac_tzjw_joinNum",{joinNum,maxJoinNum})
    if version>1 then
        lvLbStr = getlocal("ac_tzjw_lv_v"..version,{nextLv})
        joinNumLbStr = getlocal("ac_tzjw_joinNum_v"..version,{joinNum,maxJoinNum})
    end
    local lvLb=GetTTFLabelWrap(lvLbStr,G_t5,CCSizeMake(lvBgW*0.5-25,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lvLb:setAnchorPoint(ccp(0,0.5))
    lvLb:setPosition(ccp(lvBg:getPositionX()-lvBgW*0.5 + 20,lvBg:getPositionY()+lvBgH - 28))
    self.bgLayer:addChild(lvLb)
    lvLb:setTag(11)

    local joinNumLb=GetTTFLabelWrap(joinNumLbStr,G_t5,CCSizeMake(lvBgW*0.5-25,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    joinNumLb:setAnchorPoint(ccp(1,0.5))
    joinNumLb:setPosition(ccp(lvBg:getPositionX()+lvBgW*0.5-20,lvLb:getPositionY()))
    self.bgLayer:addChild(joinNumLb)
    joinNumLb:setTag(12)

    local barX,barY = G_VisibleSizeWidth*0.5, posY+35

    local barBg = CCSprite:createWithSpriteFrameName(barBgStr)
    barBg:setAnchorPoint(ccp(0.5,0.5))
    barBg:setPosition(barX,barY)
    self.bgLayer:addChild(barBg)

    local kuangSp = CCSprite:createWithSpriteFrameName("ac_tzjw_kuang.png")
    kuangSp:setAnchorPoint(ccp(0.5,0.5))
    kuangSp:setPosition(barX,barY)
    self.bgLayer:addChild(kuangSp)
    kuangSp:setScaleX(barBg:getContentSize().width/kuangSp:getContentSize().width)
    kuangSp:setScaleY(barBg:getContentSize().height/kuangSp:getContentSize().height)
    kuangSp:setTag(52)
    kuangSp:setOpacity(0)

    local barSp = CCSprite:createWithSpriteFrameName(barStr)
    barSp:setAnchorPoint(ccp(0.5,0.5))
    barSp:setPosition(barX,barY)
    self.bgLayer:addChild(barSp)

    local scaleX = curExp >= upNeedExp and 0 or (upNeedExp-curExp)/upNeedExp

    local barMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
    barMask:setContentSize(CCSizeMake(barSp:getContentSize().width-5,barSp:getContentSize().height-8))
    barMask:setScaleX(scaleX)
    barMask:setAnchorPoint(ccp(1,0.5))
    barMask:setPosition(barX+barSp:getContentSize().width*0.5-2.5,barY)
    self.bgLayer:addChild(barMask)
    barMask:setTag(53)

    -- print("~~~~~~~~barMask: ", barMask:getScaleX(),barMask:getScaleY())

    local programLb = GetTTFLabel(curExp.. "/" ..upNeedExp,G_t5)
    programLb:setAnchorPoint(ccp(0.5,0.5))
    programLb:setPosition(barX,barY)
    self.bgLayer:addChild(programLb)
    programLb:setTag(54)

    local guangBiaoSp = CCSprite:createWithSpriteFrameName("ac_tzjw_guangbiao.png")
    guangBiaoSp:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(guangBiaoSp)
    guangBiaoSp:setPosition(barMask:getPositionX()-barMask:getContentSize().width * barMask:getScaleX(),barY)
    guangBiaoSp:setTag(55)
    guangBiaoSp:setOpacity(0)
    guangBiaoSp:setScaleX(1.5)
    guangBiaoSp:setScaleY(0.75)
    guangBiaoSp:setBlendFunc(blendFunc)
    
    local liziSp = CCSprite:createWithSpriteFrameName("ac_tzjw_lizi_1.png")
    liziSp:setAnchorPoint(ccp(0.5,0.5))
    liziSp:setPosition(ccp(guangBiaoSp:getPositionX(),guangBiaoSp:getPositionY()))
    self.bgLayer:addChild(liziSp)
    liziSp:setTag(56)
    liziSp:setOpacity(0)

    local reBgStr = "public/tzjw/ac_tzjw_rewardBg.png"
    local reLbPosY = 1
    local reLbColor = ccc3(255,250,205)
    local reBtnStr1 = "common_sy2_btn.png"
    local reBtnStr2 = "common_sy2_btnDown.png"
    local reLbStr = getlocal("ac_tzjw_lvRe",{nextLv})
    if version>1 then
        reBgStr = "public/tzjw/ac_tzjw_rewardBg_v"..version..".png"
        posY = posY - 15
        reLbPosY = posY - 14
        reLbColor = ccc3(26,55,34)
        reBtnStr1 = "newYear_btn_yellow.png"
        reBtnStr2 = "newYear_btnDown_yellow.png"
        reLbStr = getlocal("ac_tzjw_lvRe_v"..version,{nextLv})
        if version == 3 or version == 4 then
            reBgStr = "public/tzjw/ac_tzjw_rewardBg_v3.png"
            reLbPosY = posY - 20
            reLbColor = ccc3(255,255,255)
            reBtnStr1 = "newYear_tthq_yellowBtn.png"
            reBtnStr2 = "newYear_tthq_yellowBtnDown.png"
        end
    else
        posY = posY + 40
        reLbPosY = posY - 60
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local reBg = CCSprite:create(reBgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    reBg:setAnchorPoint(ccp(0.5,1))
    reBg:setPosition(G_VisibleSizeWidth*0.5,posY)
    self.bgLayer:addChild(reBg)

    local reBgScaleY = 1
    if version == 3 or version == 4 then
        reBgScaleY = 178/G_getH(reBg)
    end
    reBg:setScaleY(reBgScaleY)

    local reLb=GetTTFLabelWrap(reLbStr,G_getLS(20,14),CCSizeMake(lvBgW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    reLb:setAnchorPoint(ccp(0.5,0.5))
    reLb:setPosition(ccp(G_VisibleSizeWidth*0.5,reLbPosY))
    self.bgLayer:addChild(reLb,3)
    reLb:setColor(reLbColor)
    reLb:setTag(13)

    if version>1 then
        local lbBgStr = "ac_tzjw_reLbBg.png"
        local rect1 = CCRect(25,15,1,1)
        local bgHeight = reLb:getContentSize().height+5
        if version == 3 or version == 4 then
            lbBgStr = "ac_tzjw_reLbBg_v3.png"
            rect1 = CCRect(109,19,1,1)
            bgHeight = 38
        end
        local reLbBg = LuaCCScale9Sprite:createWithSpriteFrameName(lbBgStr, rect1,function ( ... ) end)
        reLbBg:setContentSize(CCSizeMake(reLb:getContentSize().width-200, bgHeight))
        reLbBg:setAnchorPoint(ccp(0.5,0.5))
        reLbBg:setPosition(ccp(G_VisibleSizeWidth*0.5,reLbPosY))
        self.bgLayer:addChild(reLbBg,2)
    end

    posY = posY - reBg:getContentSize().height * reBgScaleY

    --奖励
    local function callBack(...)
        return self:eventHandler(...)
    end
    local tvHeight = 100
    local tvPosY = 1
    if version>1 then
        tvHeight = 110
        tvPosY = posY + 40
    else
        tvPosY = posY + 50
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth,tvHeight), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, tvPosY)
    self.tv:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(self.tv)

    local function clickReBtn(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function callFun()
            self:updateUI()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjw/acTzjwRewardSDialog"
        local td = acTzjwRewardSDialog:new(callFun)
        td:init(self.layerNum+1)
    end

    local reBtnPosY = 1
    if version>1 and version == 2 then
        reBtnPosY=posY + 15
    elseif version == 3  or version == 4 then
        reBtnPosY=posY + 35
    else
        reBtnPosY=posY + 30
    end
    local reBtn=GetButtonItem(reBtnStr1,reBtnStr2,reBtnStr2,clickReBtn,nil, " ",G_getLS(20,14))
    reBtn:setAnchorPoint(ccp(0.5,0.5))
    local reMenu=CCMenu:createWithItem(reBtn)
    reMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    reMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,reBtnPosY))
    self.bgLayer:addChild(reMenu)

    local btnLbColor = ccc3(255, 255, 255)
    if version == 3 or version == 4 then
        btnLbColor = ccc3(76,64,40)
        reBtn:setScaleX(144/G_getW(reBtn))
        reBtn:setScaleY(47/G_getH(reBtn))
    end
    local btnLb=G_addLb(self.bgLayer, ccp(reMenu:getPositionX(), reMenu:getPositionY()), getlocal("activity_chunjiepansheng_click_kan"), G_getLS(20,14), {fColor=btnLbColor, anchorCcp=ccp(0.5,0.5)})

    self.redSp=G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5+66,reBtnPosY+20), "IconTip.png" , {scale=0.8, anchorCcp=ccp(0.5,0.5)})
    if acTzjwVoApi:checkIFGetAllLvRe()==0 then
        self.redSp:setOpacity(255)
    else
        self.redSp:setOpacity(0)
    end

    local btnY = posY - 75
    local btnX1,btnX2=160,G_VisibleSizeWidth - 160
    local iconSize = 40
    local space = 5--文字图标间隔5
    local fontSize = G_getLS(20,18)
    local repairCfg = acVo.acCfg.donateList[1]
    if repairCfg then
        local needGemsNum = repairCfg.donateCost--主动维修花费
        local getItem = FormatItem(repairCfg.regular.reward)[1]

        local function repairBack()
            self:updateUI(2)
        end

        local function clickRepairBtn(tag,object)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local selfAlliance = allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.aid and selfAlliance.aid>0 then
                local function onGotoRecharge()
                    G_closeAllCommonDialog()
                end
                if needGemsNum>playerVoApi:getGems() then --金币不足
                    GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+1,needGemsNum,onGotoRecharge)
                else
                    local function selectRepairNum()
                        local function gotoReapir(num)
                            local repairCost = needGemsNum * num
                            if repairCost>playerVoApi:getGems() then --金币不足
                                GemsNotEnoughDialog(nil,nil,repairCost-playerVoApi:getGems(),self.layerNum+1,repairCost,onGotoRecharge)
                            else
                                acTzjwVoApi:repair(num,repairBack,repairCost)--多选维修次数
                            end
                        end
                        local costTb = {}
                        costTb["gem"] = needGemsNum
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjw/acTzjwRepairNumSelectDialog"
                        local sd=acTzjwRepairNumSelectDialog:new()
                        local btnStr1 = getlocal("ac_tzjw_btn1")
                        local tip1 = getlocal("ac_tzjw_sub1_tip1")
                        if self.version>1 then
                            btnStr1 = getlocal("ac_tzjw_btn1_v"..self.version)
                            local propItem1,propItem2 = acTzjwVoApi:getPropCfg()
                            tip1 = getlocal("ac_tzjw_sub1_tip1_v"..self.version,{propItem1.name})
                        end
                        sd:init(self.layerNum+1,costTb,gotoReapir,99,1,btnStr1)
                    end
                    if acTzjwVoApi:getJoinNum() >= maxJoinNum and acTzjwVoApi:getJoinFlag() ==false and acTzjwVoApi:checkIfShowRepairMaxTip() == false then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),selectRepairNum,getlocal("dialog_title_prompt"),tip1,nil,self.layerNum+1)
                        acTzjwVoApi:setAfterShowRepairMaxTip()
                    else
                        selectRepairNum()
                    end
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_tzjw_sub1_tip3"),30)
            end
        end

        local repairBtnStr1 = "common_cb_btn.png"
        local repairBtnStr2 = "common_cb_btn.png"
        local btnStr1 = getlocal("ac_tzjw_btn1")
        if self.version>1 then
            repairBtnStr1 = "newYear_btn_blue.png"
            repairBtnStr2 = "newYear_btnDown_blue.png"
            btnStr1 = getlocal("ac_tzjw_btn1_v"..self.version)
        end
        if version == 3 or version == 4 then
            repairBtnStr1 = "ac_common_btn15.png"
            repairBtnStr2 = "ac_common_btn16.png"
        end
        self.repairBtn=GetButtonItem(repairBtnStr1,repairBtnStr2,repairBtnStr2,clickRepairBtn,nil,btnStr1,G_t5)
        self.repairBtn:setAnchorPoint(ccp(0.5,0.5))
        local repairMenu=CCMenu:createWithItem(self.repairBtn)
        repairMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        repairMenu:setPosition(ccp(btnX1,btnY))
        self.bgLayer:addChild(repairMenu)

        --消耗
        local costIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        costIcon:setScale(iconSize/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
        costIcon:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(costIcon)

        local costNumLb = GetTTFLabel(needGemsNum,fontSize)
        costNumLb:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(costNumLb)
        
        local totalW = iconSize + costNumLb:getContentSize().width + space
        costIcon:setPosition(ccp(btnX1-totalW*0.5,btnY+30+iconSize*0.5))
        costNumLb:setPosition(ccp(costIcon:getPositionX()+space+iconSize,costIcon:getPositionY()))

        local getIcon = CCSprite:createWithSpriteFrameName(getItem.pic)
        getIcon:setScale(iconSize/math.max(getIcon:getContentSize().width,getIcon:getContentSize().height))
        getIcon:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(getIcon) 

        local getNumLb = GetTTFLabel("x"..getItem.num,G_t5)
        getNumLb:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(getNumLb)

        local getLb = GetTTFLabel(getlocal("ac_tzjw_canGet"),G_t5)
        if getLb:getContentSize().width > 200 then
            getLb = GetTTFLabelWrap(getlocal("ac_tzjw_canGet"),G_t5,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        end
        getLb:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(getLb)
        
        local totalW = iconSize + getNumLb:getContentSize().width + getLb:getContentSize().width + space * 2
        getLb:setPosition(ccp(btnX1 - totalW * 0.5,btnY-30-iconSize*0.5))
        getIcon:setPosition(ccp(getLb:getPositionX()+space+getLb:getContentSize().width,getLb:getPositionY()))
        getNumLb:setPosition(ccp(getIcon:getPositionX()+space+iconSize,getLb:getPositionY()))
    end
        

    local donateCfg = acVo.acCfg.donateList[2]
    if donateCfg then
        local costItem = FormatItem(donateCfg.donateProp2)[1]
        local getItem = FormatItem(donateCfg.regular.reward)[1]
        local function donateBack()
            self:updateUI(1)
        end

        local function clickDonateBtn(tag,object)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local selfAlliance = allianceVoApi:getSelfAlliance()
            local tip2 = getlocal("ac_tzjw_sub1_tip2")
            local tip4 = getlocal("ac_tzjw_sub1_tip4")
            if self.version>1 then
                tip2 = getlocal("ac_tzjw_sub1_tip2_v"..self.version)
                tip4 = getlocal("ac_tzjw_sub1_tip4_v"..self.version)
            end
            if selfAlliance and selfAlliance.aid and selfAlliance.aid>0 then
                local pNumTb = acTzjwVoApi:getPropNumTb()
                local id = costItem.id
                if self.version>1 and self.version == 2 then
                    if id ==4 then
                        id=1
                    elseif id==5 then
                        id=2
                    elseif id==6 or id==7 then
                        id=3
                    end
                elseif version == 3 or version == 4 then
                    if id==8 or id==11 then
                        id=1
                    elseif id==9 or id==12 then
                        id=2
                    elseif id==10 or id==13 then
                        id=3
                    end
                end
                local hadNum = pNumTb[id]
                if costItem.num>hadNum then --道具不足
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tip4,30)
                elseif acTzjwVoApi:getJoinNum() >= maxJoinNum and acTzjwVoApi:getJoinFlag() ==false and acTzjwVoApi:checkIfShowDonateMaxTip() == false then
                    local function gotoDonate()
                        acTzjwVoApi:donate(hadNum,donateBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoDonate,getlocal("dialog_title_prompt"),tip2,nil,self.layerNum+1)
                    acTzjwVoApi:setAfterShowDonateMaxTip()
                else
                    acTzjwVoApi:donate(hadNum,donateBack)
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_tzjw_sub1_tip3"),30)
            end
        end

        local donateBtnStr1 = "common_cb_btn.png"
        local donateBtnStr2 = "common_cb_btn.png"
        local btnStr2 = getlocal("ac_tzjw_btn2")
        if self.version>1 then
            donateBtnStr1 = "newYear_btn_yellow.png"
            donateBtnStr2 = "newYear_btnDown_yellow.png"
            btnStr2 = getlocal("ac_tzjw_btn2_v"..self.version)
        end
        if version == 3 or version == 4 then
            donateBtnStr1 = "ac_common_btn15.png"
            donateBtnStr2 = "ac_common_btn16.png"
        end
        self.donateBtn=GetButtonItem(donateBtnStr1,donateBtnStr2,donateBtnStr2,clickDonateBtn,nil,btnStr2,G_t5)
        self.donateBtn:setAnchorPoint(ccp(0.5,0.5))
        local donateMenu=CCMenu:createWithItem(self.donateBtn)
        donateMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        donateMenu:setPosition(ccp(btnX2,btnY))
        self.bgLayer:addChild(donateMenu) 

        --消耗
        local costIcon = CCSprite:createWithSpriteFrameName(costItem.pic)
        costIcon:setScale(iconSize/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
        costIcon:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(costIcon)
        costIcon:setTag(14)
        
        local pNumTb = acTzjwVoApi:getPropNumTb()
        local costNumLb = GetTTFLabel(tostring(pNumTb[3]),fontSize)
        costNumLb:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(costNumLb)
        costNumLb:setTag(15)
        if pNumTb[3] > 0 then
            costNumLb:setColor(G_ownedColor)
        else
            costNumLb:setColor(G_notOwnedColor)
        end
        
        local totalW = iconSize + costNumLb:getContentSize().width + space
        costIcon:setPosition(ccp(btnX2-totalW*0.5,btnY+30+iconSize*0.5))
        costNumLb:setPosition(ccp(costIcon:getPositionX()+space+iconSize,costIcon:getPositionY()))

        local getIcon = CCSprite:createWithSpriteFrameName(getItem.pic)
        getIcon:setScale(iconSize/math.max(getIcon:getContentSize().width,getIcon:getContentSize().height))
        getIcon:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(getIcon) 

        local getNumLb = GetTTFLabel("x"..getItem.num,G_t5)
        getNumLb:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(getNumLb)

        local getLb = GetTTFLabel(getlocal("ac_tzjw_canGet"),G_t5)
        if getLb:getContentSize().width > 200 then
            getLb = GetTTFLabelWrap(getlocal("ac_tzjw_canGet"),G_t5,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        end
        getLb:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(getLb)
        
        local totalW = iconSize + getNumLb:getContentSize().width + getLb:getContentSize().width + space * 2
        getLb:setPosition(ccp(btnX2 - totalW * 0.5,btnY-30-iconSize*0.5))
        getIcon:setPosition(ccp(getLb:getPositionX()+space+getLb:getContentSize().width,getLb:getPositionY()))
        getNumLb:setPosition(ccp(getIcon:getPositionX()+space+iconSize,getLb:getPositionY())) 
    end  
end
function acTzjwTab1:hideMainUI()
end

function acTzjwTab1:getYPos(s4)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    return s4 + yPosOffset / 2
end

function acTzjwTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, 100)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        if self.reTb then
            -- print("~~~~~~self.reTb: ", SizeOfTable(self.reTb))
            -- G_dayin(self.reTb)
            local iconX = (G_VisibleSizeWidth * 0.5) - (SizeOfTable(self.reTb) * 90 * 0.5) + 45
            local function checkTvScroll()
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            for k,v in pairs(self.reTb) do
                local iconSize = 80
                if self.version>1 then
                    iconSize = 70
                end
                local rewardSp,scale=G_getItemIcon(v,iconSize,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
                rewardSp:setAnchorPoint(ccp(0.5,0.5))
                rewardSp:setPosition(ccp(iconX,50))
                cell:addChild(rewardSp,2)
                rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)

                if self.version>1 and self.version == 2 then
                    rewardSp:setPosition(ccp(iconX,45))

                    local rewardSpBg = CCSprite:createWithSpriteFrameName("ac_tzjw_rewardSpBg.png")
                    -- rewardSpBg:setScale(100/rewardSpBg:getContentSize().width)
                    rewardSpBg:setAnchorPoint(ccp(0.5,0.5))
                    rewardSpBg:setPosition(ccp(iconX,45))
                    cell:addChild(rewardSpBg) 
                elseif self.version == 3 then
                    rewardSp:setPosition(ccp(iconX, 50))
                end

                iconX = iconX + 90
            end
        end
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

--acFlag 播放动画标识 1 普通/捐献 2 高级/主动建筑
function acTzjwTab1:updateUI(acFlag)
    local acVo = acTzjwVoApi:getAcVo()
    local curLv,curExp = acTzjwVoApi:getCurLvAndExp()
    local nextLv = math.min(curLv+1,SizeOfTable(acVo.acCfg.lvRewardList))
    local nextCfg = acVo.acCfg.lvRewardList[nextLv]
    local upNeedExp = nextCfg.exp
    local maxJoinNum = acVo.acCfg.donateLimit
    local joinNum = acVo.joinNum
    self.reTb = FormatItem(nextCfg.reward,nil,true)

    local lvLb = tolua.cast(self.bgLayer:getChildByTag(11), "CCLabelTTF")
    local joinNumLb = tolua.cast(self.bgLayer:getChildByTag(12), "CCLabelTTF")
    local reLb = tolua.cast(self.bgLayer:getChildByTag(13), "CCLabelTTF")
    local costIcon = tolua.cast(self.bgLayer:getChildByTag(14), "CCSprite")
    local costNumLb = tolua.cast(self.bgLayer:getChildByTag(15), "CCLabelTTF")
    local version = acTzjwVoApi:getVersion( )
    if lvLb then
        if version>1 then
            lvLb:setString(getlocal("ac_tzjw_lv_v"..version,{nextLv}))
        else
            lvLb:setString(getlocal("ac_tzjw_lv",{nextLv}))
        end
    end
    if joinNumLb then
        joinNumLb:setString(getlocal("ac_tzjw_joinNum",{joinNum,maxJoinNum}))
    end
    if reLb then
        if version > 1 then
            reLb:setString(getlocal("ac_tzjw_lvRe_v"..version,{nextLv}))
        else
            reLb:setString(getlocal("ac_tzjw_lvRe",{nextLv}))
        end
    end

    if self.redSp then
        if acTzjwVoApi:checkIFGetAllLvRe()==0 then
            self.redSp:setOpacity(255)
        else
            self.redSp:setOpacity(0)
        end
    end

    if costIcon and costNumLb then
        local pNumTb = acTzjwVoApi:getPropNumTb()
        costNumLb:setString(tostring(pNumTb[3]))
        if pNumTb[3] > 0 then
            costNumLb:setColor(G_ownedColor)
        else
            costNumLb:setColor(G_notOwnedColor)
        end
        local iconSize = 40
        local space = 5--文字图标间隔5
        local totalW = iconSize + costNumLb:getContentSize().width + space
        costIcon:setPositionX(G_VisibleSizeWidth - 160-totalW*0.5)
        costNumLb:setPositionX(costIcon:getPositionX()+space+iconSize)
    end
    
    --刷新奖励显示
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self.parentDialog then
        self.parentDialog:update()
    end

    if acFlag then
        if acFlag == 2 then
            local lvBgAcSP = tolua.cast(self.bgLayer:getChildByTag(51), "CCSprite")
            if lvBgAcSP then
                local acArr=CCArray:create()    
                for kk=1,10 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_tzjw_lvBg_ac"..kk..".png")
                    acArr:addObject(frame)
                end
                local lvBgAnimation=CCAnimation:createWithSpriteFrames(acArr)
                lvBgAnimation:setDelayPerUnit(0.07)
                lvBgAcSP:runAction(CCAnimate:create(lvBgAnimation))
            end
        end

        local kuangSp = tolua.cast(self.bgLayer:getChildByTag(52), "CCSprite")
        if kuangSp then
            local acArr=CCArray:create()
            acArr:addObject(CCFadeTo:create(0.13,255))
            acArr:addObject(CCFadeTo:create(0.2,0))
            acArr:addObject(CCFadeTo:create(0.17,255))
            acArr:addObject(CCFadeTo:create(0.17,0))
            kuangSp:runAction(CCSequence:create(acArr))
        end
        if self.oldLv == curLv and curExp >= upNeedExp then
            --达到最大级后继续建筑或捐献,无进度动画
        else
            local barMask = tolua.cast(self.bgLayer:getChildByTag(53), "CCSprite")
            local programLb = tolua.cast(self.bgLayer:getChildByTag(54), "CCLabelTTF")
            local guangBiaoSp = tolua.cast(self.bgLayer:getChildByTag(55), "CCSprite")
            local liziSp = tolua.cast(self.bgLayer:getChildByTag(56), "CCSprite")

            local endScaleX = curExp >= upNeedExp and 0 or (upNeedExp-curExp)/upNeedExp
            local time1
            if self.oldLv ~= curLv then--阶段提升需要播放两段动画,先到头再重新开始
                self.oldLv = curLv
                local curSacleX = barMask:getScaleX()
                time1 = math.floor(((curSacleX/(curSacleX+1-endScaleX))* 0.67) * 100) * 0.01
                -- print("~~~~~~~~~~~: time1",time1)
                local acArr=CCArray:create()
                acArr:addObject(CCScaleTo:create(time1,0,barMask:getScaleY()))
                acArr:addObject(CCScaleTo:create(0.01,1,barMask:getScaleY()))
                acArr:addObject(CCScaleTo:create(0.67-time1,endScaleX,barMask:getScaleY()))
                barMask:runAction(CCSequence:create(acArr))
            else
                barMask:runAction(CCScaleTo:create(0.67,endScaleX,barMask:getScaleY()))
            end
            programLb:setString(curExp.. "/" ..upNeedExp)

            local endX = barMask:getPositionX()-barMask:getContentSize().width * endScaleX
            if guangBiaoSp then
                local acArr=CCArray:create()
                acArr:addObject(CCFadeTo:create(0.13,255))
                acArr:addObject(CCDelayTime:create(0.4))
                acArr:addObject(CCFadeTo:create(0.14,0))

                local acArr2=CCArray:create()
                acArr2:addObject(CCScaleTo:create(0.1,0.7,1.3))
                acArr2:addObject(CCScaleTo:create(0.1,1.5,0.75))
                acArr2:addObject(CCScaleTo:create(0.1,0.7,1.3))
                acArr2:addObject(CCScaleTo:create(0.1,1.5,0.75))
                acArr2:addObject(CCScaleTo:create(0.1,0.7,1.3))
                acArr2:addObject(CCScaleTo:create(0.1,1.5,0.75))
                acArr2:addObject(CCScaleTo:create(0.1,0.7,1.3))

                local acArr3 = CCArray:create()
                if time1 then
                    local acArr4=CCArray:create()
                    acArr4:addObject(CCMoveTo:create(time1,ccp(barMask:getPositionX(),guangBiaoSp:getPositionY())))
                    acArr4:addObject(CCMoveTo:create(0.01,ccp(barMask:getPositionX()-barMask:getContentSize().width,guangBiaoSp:getPositionY())))
                    acArr4:addObject(CCMoveTo:create(0.67-time1,ccp(endX,guangBiaoSp:getPositionY())))
                    acArr3:addObject(CCSequence:create(acArr4))
                else
                    acArr3:addObject(CCMoveTo:create(0.67,ccp(endX,guangBiaoSp:getPositionY())))
                end
                acArr3:addObject(CCSequence:create(acArr))
                acArr3:addObject(CCSequence:create(acArr2))
                guangBiaoSp:runAction(CCSpawn:create(acArr3))
            end

            if liziSp then
                local acArr=CCArray:create()
                for kk=1,10 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_tzjw_lizi_"..kk..".png")
                    acArr:addObject(frame)
                end
                local liziAnimation=CCAnimation:createWithSpriteFrames(acArr)
                liziAnimation:setDelayPerUnit(0.03)

                local acArr2=CCArray:create()
                acArr2:addObject(CCFadeTo:create(0.1,255))
                acArr2:addObject(CCDelayTime:create(0.6))
                acArr2:addObject(CCFadeTo:create(0.1,0))

                local acArr3 = CCArray:create()
                if time1 then
                    local acArr4=CCArray:create()
                    acArr4:addObject(CCMoveTo:create(time1,ccp(barMask:getPositionX(),liziSp:getPositionY())))
                    acArr4:addObject(CCMoveTo:create(0.01,ccp(barMask:getPositionX()-barMask:getContentSize().width,liziSp:getPositionY())))
                    acArr4:addObject(CCMoveTo:create(0.67-time1,ccp(endX,liziSp:getPositionY())))
                    acArr3:addObject(CCSequence:create(acArr4))
                else
                    acArr3:addObject(CCMoveTo:create(0.67,ccp(endX,liziSp:getPositionY())))
                end
                acArr3:addObject(CCAnimate:create(liziAnimation))
                acArr3:addObject(CCSequence:create(acArr2))
                liziSp:runAction(CCSpawn:create(acArr3))
            end
        end
    end
end

function acTzjwTab1:dispose()
    self.parentDialog = nil
    self.oldLv = nil
    self.repairBtn = nil
    self.donateBtn = nil
    self.reTb = nil
    self.bigBg = nil
    self.tv = nil
end
