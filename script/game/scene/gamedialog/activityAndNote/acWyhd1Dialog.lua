acWyhd1Dialog=commonDialog:new()

function acWyhd1Dialog:new(closeCallFunc)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

    self.closeCallFunc=closeCallFunc

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acWyjz/acWyjz.plist")
    spriteController:addTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz2.plist")
    spriteController:addTexture("public/acWyjz/acWyjz2.pvr.ccz")
    spriteController:addPlist("public/acJscs2/acJscs2.plist")
    spriteController:addTexture("public/acJscs2/acJscs2.pvr.ccz")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    G_ap("public/acsznczfl")
    G_ap("public/acWyjz/acWyjz5")

    return nc
end 

function acWyhd1Dialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wyhd then
            acWyhdVoApi:updateData(sData.data.wyhd) 
            self:initTitle()
        end
    end
    socketHelper:wyhd_refresh(realSwitchSubTab)
end

function acWyhd1Dialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.showHint = true

    local vo = acWyhdVoApi:getAcVo()

    --屏蔽层 ac_jscs2_bottom.png
    local topForbidBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidBg2:setContentSize(CCSizeMake(G_SW,480))
    topForbidBg2:setVisible(false)
    topForbidBg2:setAnchorPoint(ccp(1,1))
    topForbidBg2:setPosition(G_SW,G_SH)--150
    self.bgLayer:addChild(topForbidBg2,21)
   
   
    if vo.version == 1 then
        local titleBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-5), "ac_wyjz_TitleBg.png", {anchorCcp=ccp(0.5,1)})

        -- 关闭按钮
        local function close()
            PlayEffect(audioCfg.mouseClick)
            if self.closeCallFunc then
                self.closeCallFunc()
            end
            self:close()
        end
        local closeBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
        closeBkg:setContentSize(CCSizeMake(50, 50))
        closeBkg:setAnchorPoint(CCPointMake(1,1))
        closeBkg:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
        closeBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        titleBg:addChild(closeBkg, 3)
        closeBkg:setOpacity(0)
        local closeBtnItem = GetButtonItem("ac_wyjz_closeBtn2.png", "ac_wyjz_closeBtn1.png", "ac_wyjz_closeBtn1.png", close, nil, nil, nil);
        closeBtnItem:setPosition(0, 0)
        closeBtnItem:setAnchorPoint(CCPointMake(1,1))
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.closeBtn:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
        titleBg:addChild(self.closeBtn, 3)
    end

    --G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_wyhd_opaBkg.png", CCRect(20,20,5,5), CCSizeMake(300, 300), {anchorCcp=ccp(0.5,1)})

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bannerPic 
    if  vo.version == 1 then  
        bannerPic =CCSprite:create("public/acWyjz/ac_wyhd_banner1.jpg")
    elseif vo.version == 2  or vo.version == 3 then 
        local bkgW=G_VisibleSizeWidth
        local bkgH=G_VisibleSizeHeight
        local qxbkg = LuaCCScale9Sprite:createWithSpriteFrameName("acsznczfl_qx_bkg.png",CCRect(1, 1, 1, 1),function()end)
        qxbkg:setContentSize(CCSizeMake(bkgW,bkgH))
        qxbkg:setAnchorPoint(ccp(0.5,0.5))
        qxbkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5 - 80))
        self.bgLayer:addChild(qxbkg)
        bannerPic =CCSprite:create("public/acWyjz/ac_wyhd_banner1_2.jpg")
        if vo.version == 2 then
            G_addSp_noPlist(self.bgLayer, "public/acWyjz/ac_qx21_bottom.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5,0)})
        else
            G_addSp_noPlist(self.bgLayer, "public/acWyjz/ac_fq21_bottom.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5,0)})
        end
    else
        bannerPic =CCSprite:create("public/acWyjz/ac_wyhd_banner1.jpg")
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bannerPic:setAnchorPoint(ccp(0.5,1))
    bannerPic:setPosition(G_SW/2, G_SH - 80)
    self.bgLayer:addChild(bannerPic,5)

    local timeBkg = G_addScale9Sp(bannerPic, ccp(G_getW(bannerPic)/2, (G_getH(bannerPic))), "ac_wyhd_grayBg.png", CCRect(1,1,1,1), CCSizeMake(G_getW(bannerPic) , 55), {anchorCcp=ccp(0.5,1)} )
    local timeLb1,timeLb2 = G_addAcTime(timeBkg, vo.st, vo.st + 24*60*60*vo.acCfg.donationDays-1, ccp(G_getW(timeBkg)/2, (G_getH(timeBkg)-5)), {anchorCcp=ccp(0.5,1),type=1,fsize=G_getLS(20,14)})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    if vo.version == 1 then
        G_addInfoBtn(bannerPic, self.layerNum, ccp(G_SW - 25, G_getH(bannerPic)-25), 8, "ac_wyhd1_info",{touchNum=5, scale=1,childNum=5,paramTb={{},{},{},{},{},{vo.acCfg.donateLimit},{},{vo.acCfg.rankLimit}}})
    elseif vo.version == 2 then
        G_addInfoBtn(bannerPic, self.layerNum, ccp(G_SW - 25, G_getH(bannerPic)-25), 8, "ac_wyhd1_v2_info",{touchNum=5, scale=1,childNum=5,paramTb={{},{},{},{},{},{vo.acCfg.donateLimit},{},{vo.acCfg.rankLimit}}})
    elseif vo.version == 3 then 
        G_addInfoBtn(bannerPic, self.layerNum, ccp(G_SW - 25, G_getH(bannerPic)-25), 8, "ac_wyhd1_v3_info",{touchNum=5, scale=1,childNum=5,paramTb={{},{},{},{},{},{vo.acCfg.donateLimit},{},{vo.acCfg.rankLimit}}})
    end

    --排行榜按钮
    local function showRankDialog(rankData)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWyhdRankSDialog"
        local td = acWyhdRankSDialog:new()
        td:init(self.layerNum+1,rankData)
    end
    local function clickRank()
        local selfAlliance = allianceVoApi:getSelfAlliance()
        if selfAlliance and selfAlliance.aid and selfAlliance.aid>0 then
            acWyhdVoApi:getRankData(showRankDialog)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab1_lb5"),30)
        end
    end
    if  vo.version == 1 then 
        G_addBtn(bannerPic, self.layerNum, ccp(G_getW(bannerPic)-20,G_is5x(280,380)), "", "ac_wyjz_rankBtn.png", "ac_wyjz_rankBtn.png", clickRank, {anchorCcp=ccp(1,0)})
    else
        G_addBtn(bannerPic, self.layerNum, ccp(G_getW(bannerPic)-20,G_is5x(80,180)), "", "ac_wyjz_rankBtn.png", "ac_wyjz_rankBtn.png", clickRank, {anchorCcp=ccp(1,0)})
    end

    self:refreshUI()
end

function acWyhd1Dialog:refreshUI()
    local vo = acWyhdVoApi:getAcVo()

    if self.refrshBkg ~= nil then
        self.refrshBkg:removeFromParentAndCleanup(true)
    end

    --self.refrshBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-G_is5x(560,460)), "ac_wyhd_bkg.png", CCRect(20,230,5,5), CCSizeMake(642, 480), {anchorCcp = ccp(0.5, 1),childNum=6})
    local roundbgstr
    if vo.version == 1 then
        self.refrshBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-G_is5x(560,460)), "ac_wyhd_bkg.png", CCRect(20,230,5,5), CCSizeMake(642, 480), {anchorCcp = ccp(0.5, 1),childNum=6})
        G_addSp(self.refrshBkg, ccp(0, 50), "ac_jscs2_bottom.png", {anchorCcp = ccp(0, 1)})
        roundbgstr = "ac_wyhd_opaBkg.png"
    elseif vo.version == 2  or vo.version == 3 then
        if vo.version == 2 then
            self.refrshBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-G_is5x(500,400)), "ac_wyhd_bkg_2.png", CCRect(20,230,5,5), CCSizeMake(642, 480), {anchorCcp = ccp(0.5, 1),childNum=6})
        else
            self.refrshBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-G_is5x(500,400)), "ac_wyhd_bkg_3.png", CCRect(20,230,5,5), CCSizeMake(642, 480), {anchorCcp = ccp(0.5, 1),childNum=6})
        end
        roundbgstr = "ac_wyhd_opaBkg_2.png"
    end

    local curLv = #vo.acCfg.lvRewardList
    for k, v in pairs(vo.acCfg.lvRewardList) do
        if vo.totalExp < v.exp then
            curLv = k - 1
            break
        end
    end
    if curLv < 10 then
        curLv = curLv + 1
    end
    G_addLb(self.refrshBkg, ccp(G_SW/2,G_getH(self.refrshBkg)-5), getlocal("ac_tzjw_lv",{curLv}), G_getLS(20,14), {anchorCcp=ccp(0.5,1)})

    --进度条 
    local proBkg = G_addScale9Sp(self.refrshBkg, ccp(G_SW/2,416), roundbgstr, CCRect(20,20,5,5), CCSizeMake(G_SW-40, 80), {anchorCcp=ccp(0.5,1)})
    local prolb = G_addLb(proBkg, ccp(30,G_getH(proBkg)-5), getlocal("ac_wyhd_lb5",{vo.joinNum,vo.acCfg.donateLimit}), G_getLS(20,14), {anchorCcp=ccp(0,1),fColor=G_subTitleColor})
    if vo.version == 2 then
        prolb:setString(getlocal("ac_wyhd_lb5_v2",{vo.joinNum,vo.acCfg.donateLimit}))
        prolb:setColor(ccc3(243, 209, 92))
    elseif vo.version == 3 then
        prolb:setString(getlocal("ac_wyhd_lb5_v3",{vo.joinNum,vo.acCfg.donateLimit}))
        prolb:setColor(ccc3(243, 209, 92))
    end
    local bkgSp,proSp,proLb =    G_addPro(proBkg, ccp(G_getW(proBkg)/2,30), "common_bar1.png", "common_bar2.png", vo.totalExp, vo.acCfg.lvRewardList[curLv].exp, {anchorX=0.5,isShowLb=true,scaleX=1.2})
    proLb:setScaleX(1/1.2)

    --阶段奖励
    local rewardBkg = G_addScale9Sp(self.refrshBkg, ccp(G_SW/2,331), roundbgstr, CCRect(20,20,5,5), CCSizeMake(G_SW-40, 180), {anchorCcp=ccp(0.5,1)})
    local textBkg = G_addSp(rewardBkg, ccp(G_getW(rewardBkg)/2,G_getH(rewardBkg)-5), "ac_wyhd_headerBg.png", {anchorCcp = ccp(0.5, 1),scaleX=(G_SW-40)/640})
    local text1 = G_addLb(textBkg, ccp(G_getW(textBkg)/2,G_getH(textBkg)/2), getlocal("ac_tzjw_reward",{curLv}), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})
    text1:setScaleX(640/(G_SW-40))

    if curLv ~= 0 then
        local rewardTb = FormatItem(vo.acCfg.lvRewardList[curLv].reward,nil,true)
        for k, v in pairs(rewardTb) do
            G_addItem(rewardBkg, self.layerNum, ccp(20+(k-1)*80,35), 70, v, {anchorCcp=ccp(0,0),isShowNum=true})
        end
    end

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
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWyhdRewardSDialog"
        local td = acWyhdRewardSDialog:new(callFun)
        td:init(self.layerNum+1)
    end

    local checkLvr = G_addBtn(rewardBkg, self.layerNum, ccp(G_getW(rewardBkg)-20,35), getlocal("activity_chunjiepansheng_click_kan"), "BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", clickReBtn, {anchorCcp=ccp(1,0)})
    if acWyhdVoApi:canReward1() == true then
        G_addRedPointSp(checkLvr,ccp(checkLvr:getContentSize().width, checkLvr:getContentSize().height-5))
    end
    
    --维修按钮
    local inDonationDays = true
    if (vo.st + 24*60*60*vo.acCfg.donationDays) < base.serverTime then
        inDonationDays = false
    end
    local function clickRepairBtn(tag,object)
        local btnStr1 = getlocal("ac_wyhd_lb1")
        local tip1 = getlocal("ac_wyhd_lb2")
        if vo.version == 2 then
            btnStr1 = getlocal("ac_wyhd_lb1_v2")
            tip1 = getlocal("ac_wyhd_lb2_v2")
        elseif vo.version == 3 then
            btnStr1 = getlocal("ac_wyhd_lb1_v3")
            tip1 = getlocal("ac_wyhd_lb2_v3")
        end
        local selfAlliance = allianceVoApi:getSelfAlliance()
        if selfAlliance and selfAlliance.aid and selfAlliance.aid>0 then
            local function onGotoRecharge()
                G_closeAllCommonDialog()
            end
            if vo.acCfg.donateList[1].donateCost>playerVoApi:getGems() then --金币不足
                GemsNotEnoughDialog(nil,nil,vo.acCfg.donateList[1].donateCost-playerVoApi:getGems(),self.layerNum+1,vo.acCfg.donateList[1].donateCost,onGotoRecharge)
            else
                local function selectRepairNum()
                    local function gotoReapir(num)
                        local repairCost = vo.acCfg.donateList[1].donateCost * num
                        if repairCost>playerVoApi:getGems() then --金币不足
                            GemsNotEnoughDialog(nil,nil,repairCost-playerVoApi:getGems(),self.layerNum+1,repairCost,onGotoRecharge)
                        else
                            local function callFun()
                                self:updateUI()
                            end
                            acWyhdVoApi:repair(num,callFun,repairCost)--多选维修次数
                        end
                    end
                    local costTb = {}
                    costTb["gem"] = vo.acCfg.donateList[1].donateCost
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acWyhdRepairNumSelectDialog"
                    local sd=acWyhdRepairNumSelectDialog:new()
                    sd:init(self.layerNum+1,costTb,gotoReapir,math.floor(playerVoApi:getGems()/vo.acCfg.donateList[1].donateCost),1,btnStr1)
                end
                if vo.joinNum >= vo.acCfg.donateLimit and vo.joinFlag == 0 and self.showHint == true then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),selectRepairNum,getlocal("dialog_title_prompt"),tip1,nil,self.layerNum+1)
                    self.showHint = false
                else
                    selectRepairNum()
                end
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab1_lb5"),30)
        end
    end
    local btnstr2 = "ac_wyhd_lb1"
    if  vo and vo.version == 2 then
        btnstr2 = "ac_wyhd_lb1_v2"
    elseif vo and vo.version == 3 then
        btnstr2 = "ac_wyhd_lb1_v3"
    end
    local repaireBtn = G_addBtn(self.refrshBkg, self.layerNum, ccp(20,30), getlocal(btnstr2), "BtnRecharge.png", "BtnRecharge_Down.png", clickRepairBtn, {anchorCcp=ccp(0,0),enabled=inDonationDays})
    G_addSp(repaireBtn, ccp(G_getW(repaireBtn)/2,G_getH(repaireBtn)+20), "IconGold.png", {anchorCcp = ccp(1, 0.5)})
    G_addLb(repaireBtn, ccp(G_getW(repaireBtn)/2,G_getH(repaireBtn)+20), getlocal("ac_docksupervisor_tab1_xiaohao",{vo.acCfg.donateList[1].donateCost}), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})
    G_addLb(repaireBtn, ccp(G_getW(repaireBtn)/2+20,-20), getlocal("activity_vipAction_get"), G_getLS(20,14), {anchorCcp=ccp(1,0.5)})
    G_addItem(repaireBtn, self.layerNum, ccp(G_getW(repaireBtn)/2+20,-20), 40, FormatItem(vo.acCfg.donateList[1].regular.reward)[1], {isNoBg=true,anchorCcp=ccp(0,0.5),isHideInfoPanelNum=true})

    --捐献按钮
    local donateCfg = vo.acCfg.donateList[2]
    local costItem = FormatItem(donateCfg.donateProp2)[1]
    local getItem = FormatItem(donateCfg.regular.reward)[1]
    local function donateBack()
        self:updateUI()
    end
    local function clickDonateBtn(tag,object)
        local selfAlliance = allianceVoApi:getSelfAlliance()
        local tip2 = getlocal("ac_wyhd_lb10")
        local tip4 = getlocal("ac_wyhd_lb11")
        if vo and vo.version == 2 then 
            tip2 = getlocal("ac_wyhd_lb10_v2")
            tip4 = getlocal("ac_wyhd_lb11_v2")
        elseif vo and vo.version == 3 then 
            tip2 = getlocal("ac_wyhd_lb10_v3")
            tip4 = getlocal("ac_wyhd_lb11_v3")
        end
        if selfAlliance and selfAlliance.aid and selfAlliance.aid>0 then
            local id = costItem.id
            local hadNum = bagVoApi:getItemNumId(id)
            if costItem.num>hadNum then --道具不足
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tip4,30)
            elseif vo.joinNum >= vo.acCfg.donateLimit and vo.joinFlag == 0 and self.showHint == true then
                local function gotoDonate()
                    acWyhdVoApi:donate(hadNum,id,donateBack)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoDonate,getlocal("dialog_title_prompt"),tip2,nil,self.layerNum+1)
            else
                acWyhdVoApi:donate(hadNum,id,donateBack)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab1_lb5"),30)
        end
    end
    local btnstr1 = "ac_wyhd_lb12"
    if  vo and vo.version == 2 then 
        btnstr1 = "ac_wyhd_lb12_v2"
    elseif  vo and vo.version == 3 then 
        btnstr1 = "ac_wyhd_lb12_v3"
    end
    local donateBtn = G_addBtn(self.refrshBkg, self.layerNum, ccp(G_getW(self.refrshBkg)-20,30), getlocal(btnstr1), "BigBtnGreen.png", "BigBtnGreen_Down.png", clickDonateBtn, {anchorCcp=ccp(1,0),enabled=inDonationDays})
    G_addItem(donateBtn, self.layerNum, ccp(G_getW(donateBtn)/2,G_getH(donateBtn)+20), 40, costItem, {isNoBg=true,anchorCcp=ccp(1,0.5),isHideInfoPanelNum=true})
    G_addLb(donateBtn, ccp(G_getW(donateBtn)/2,G_getH(donateBtn)+20), getlocal("ac_docksupervisor_tab1_xiaohao",{bagVoApi:getItemNumId(costItem.id)}), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})
    G_addLb(donateBtn, ccp(G_getW(donateBtn)/2+20,-20), getlocal("activity_vipAction_get"), G_getLS(20,14), {anchorCcp=ccp(1,0.5)})
    G_addItem(donateBtn, self.layerNum, ccp(G_getW(donateBtn)/2+20,-20), 40, getItem, {isNoBg=true,anchorCcp=ccp(0,0.5),isHideInfoPanelNum=true})

end

function acWyhd1Dialog:updateUI()
    
    local vo = acWyhdVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          --在此刷新
            if acWyhd1Dialog:checkCanRefresh() == true then
                self:refreshUI()
            end
        end
    end
end

function acWyhd1Dialog:dispose()
    spriteController:removePlist("public/acWyjz/acWyjz.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz2.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz2.pvr.ccz")
    spriteController:removePlist("public/acJscs2/acJscs2.plist")
    spriteController:removeTexture("public/acJscs2/acJscs2.pvr.ccz")
    G_rp("public/acsznczfl")
    G_rp("public/acWyjz/acWyjz5")
    G_rj("public/acWyjz/ac_qx21_bottom.jpg")
    G_rj("public/acWyjz/ac_fq21_bottom.jpg")
    G_rj("public/acWyjz/ac_wyhd_banner1_2.jpg")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

    spriteController:removeTexture("public/acWyjz/ac_wyhd_banner1.jpg")
end

function acWyhd1Dialog:refreshIconTipVisible()

end

function acWyhd1Dialog:hideMainUI()

end