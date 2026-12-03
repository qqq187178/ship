acPjlxShowDialog = smallDialog:new()

function acPjlxShowDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    -- local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s227.plist"
    -- local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s227.png"
    local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s210.plist"
    local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s210.png"
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s276t9_1.plist")
    spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s276t9_1.pvr.ccz")
    spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s276t9_2.plist")
    spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s276t9_2.pvr.ccz")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    G_ap("public/acPjlx/acPjlxEff1")

    return nc
end

function acPjlxShowDialog:init(layerNum,callback,idx)
    self.layerNum = layerNum
    self.idx = idx
    self.allsp = {}
    self.slidertb = {}
    self.callback = callback
    local vo=acPjlxVoApi:getAcVo()
    local cfg=vo.acCfg

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(530, 540)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleStr = getlocal("ac_pjlx_dapao_title")
    if vo and vo.version >= 5 then
        titleStr = getlocal("ac_pjlx_sdTitle_v"..vo.version)
        if vo.version == 6 then
            titleStr = getlocal("ac_pjlx_sdTitle_v5")
        end
    end
    local titleLb = GetTTFLabel(titleStr, 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    local vo=acPjlxVoApi:getAcVo()

    --顶部背景
    local topbgstr = "ac_pjlx_dapao_topbg.png"
    if vo and vo.version >= 2 then   
        topbgstr = "ac_pjlx_dapao_topbg_v"..vo.version..".png"
    end
    local topbg =  G_addSp(self.bgLayer, ccp(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height - 50), topbgstr, {anchorCcp=ccp(0.5,1)})
    if vo and vo.version >= 7 then --版本7的水波纹
        local mH = G_getH(topbg)
        local sbw1 = G_addOneEff(topbg,ccp(170,mH - 158),10,"ac_pjlx_v7_eff_sbw_",{rotation = 5,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
        local sbw2 = G_addOneEff(topbg,ccp(333,mH - 162),10,"ac_pjlx_v7_eff_sbw_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    --小标题背景
    local smalltitleBg = G_addSp(topbg, ccp(topbg:getContentSize().width/2, topbg:getContentSize().height - 5), "ac_pjlx_dapao_smtitle_bg.png", {anchorCcp=ccp(0.5,1), childNum=2})
    local subTitleStr = getlocal("ac_pjlx_small_title_"..self.idx)
    if vo and vo.version >= 5 then
        subTitleStr = getlocal("ac_pjlx_v"..vo.version.."_small_title_"..self.idx)
        if vo.version == 6 then
            subTitleStr = getlocal("ac_pjlx_v5_small_title_"..idx)
        end
    end
    self.smalltitlelb = G_addLb(smalltitleBg, ccp(smalltitleBg:getContentSize().width/2,smalltitleBg:getContentSize().height - 10), subTitleStr, G_getLS(20,16))
    self.smalltitlelb:setAnchorPoint(ccp(0.5, 0.5))

    if vo and vo.version == 5 or vo.version == 6 then
        local y = 158
        if vo.version == 6 then
            y = 115
        end
        self.shipIcon=G_addSp(topbg, ccp(G_getW(topbg)/2, y), "ac_pjlx_v" .. vo.version .. "_shipSp_"..self.idx..".png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    end

    local vo=acPjlxVoApi:getAcVo()
    local cfg=vo.acCfg
    if vo and vo.version == 1 then
        local spstr = {"ac_pjlx_zlj_1.png","ac_pjlx_zlj_2.png","ac_pjlx_zlj_3.png","ac_pjlx_qt_2.png","ac_pjlx_qt_1.png","ac_pjlx_hwj_2.png","ac_pjlx_hwj_1.png","ac_pjlx_hm_2.png","ac_pjlx_hmj_3.png","ac_pjlx_hm_1.png"}
        for i = 1, 10 do
            self.allsp[i] =  G_addSp(topbg, ccp(cfg.loc[i][1], cfg.loc[i][2]), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            self:addBoatAni(self.allsp[i])
            self:showAni(self.allsp[i])
        end
    elseif vo and vo.version == 2 then
        local spstr = {"ac_pjlx_yd_1.png","ac_pjlx_yd_2.png","ac_pjlx_yd_3.png","ac_pjlx_yd_4.png"}
        for i = 1, 4 do
            self.allsp[i] =  G_addSp(topbg, ccp(cfg.loc[2][1], cfg.loc[2][2]), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            self:addBoatAni(self.allsp[i])
            self:showAni(self.allsp[i])
        end
    elseif vo and vo.version == 3 then
        local spstr = {"ac_pjlx_v3_c1.png","ac_pjlx_v3_c4.png","ac_pjlx_v3_c3.png","ac_pjlx_v3_c2.png"}
        for i = 1, 4 do
            self.allsp[i] =  G_addSp(topbg, ccp(cfg.loc[2][1], cfg.loc[2][2]), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            self:addBoatAni(self.allsp[i])
            self:showAni(self.allsp[i])
        end
    elseif vo and vo.version == 4 then
        local spstr = {"ac_pjlx_dapao_topbg_v4_1.png","ac_pjlx_dapao_topbg_v4_4.png","ac_pjlx_dapao_topbg_v4_3.png","ac_pjlx_dapao_topbg_v4_2.png"}
        for i = 1, 4 do
            self.allsp[i] =  G_addSp(topbg, ccp(259, 90), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            self:addBoatAni(self.allsp[i])
            self:showAni(self.allsp[i])
        end
    elseif vo and vo.version == 7 then
        local spstr = {"ac_pjlx_v7_shipSp_1.png","ac_pjlx_v7_shipSp_2.png","ac_pjlx_v7_shipSp_3.png","ac_pjlx_v7_shipSp_4.png"}
        local mH = G_getH(topbg)
        for i = 1, 4 do
            local sp_left = G_addSp(topbg, ccp(170,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            local sp_right = G_addSp(topbg, ccp(340,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            self.allsp[i] = {sp_left= sp_left,sp_right = sp_right}
            self:showAniVer7(sp_left,1)
            self:showAniVer7(sp_right,2)
        end
    elseif vo and vo.version == 8 then
        local spstr = {"ac_pjlx_v8_shipSp_1.png","ac_pjlx_v8_shipSp_2.png","ac_pjlx_v8_shipSp_3.png","ac_pjlx_v8_shipSp_4.png"}
        local mH = G_getH(topbg)
        for i = 1, 4 do
            local sp_left = G_addSp(topbg, ccp(170,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            local sp_right = G_addSp(topbg, ccp(340,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            self.allsp[i] = {sp_left= sp_left,sp_right = sp_right}
            -- self:showAniVer8(sp_left,1)
            -- self:showAniVer8(sp_right,2)
        end
    elseif vo and vo.version == 9 then
        local spstr = {"ac_pjlx_v9_shipSp_1.png","ac_pjlx_v9_shipSp_2.png","ac_pjlx_v9_shipSp_3.png","ac_pjlx_v9_shipSp_4.png"}
        local mH = G_getH(topbg)
        for i = 1, 4 do
            local sp_left = G_addSp(topbg, ccp(170,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            local sp_right = G_addSp(topbg, ccp(340,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            self.allsp[i] = {sp_left= sp_left,sp_right = sp_right}
            self:showAniVer7(sp_left,1)
            self:showAniVer7(sp_right,2)
        end
    elseif vo and vo.version == 10 then
        local spstr = {"ac_pjlx_v10_shipSp_1.png","ac_pjlx_v10_shipSp_2.png","ac_pjlx_v10_shipSp_3.png","ac_pjlx_v10_shipSp_4.png"}
        local mH = G_getH(topbg)
        for i = 1, 4 do
            local sp_left = G_addSp(topbg, ccp(170,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            local sp_right = G_addSp(topbg, ccp(340,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            self.allsp[i] = {sp_left= sp_left,sp_right = sp_right}
            self:showAniVer7(sp_left,1)
            self:showAniVer7(sp_right,2)
        end
    elseif vo and vo.version == 11 then
        local spstr = {"ac_pjlx_v11_shipSp_1.png","ac_pjlx_v11_shipSp_2.png","ac_pjlx_v11_shipSp_3.png","ac_pjlx_v11_shipSp_4.png"}
        local mH = G_getH(topbg)
        for i = 1, 4 do
            local sp_left = G_addSp(topbg, ccp(170,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            local sp_right = G_addSp(topbg, ccp(340,mH - 149), spstr[i], {anchorCcp=ccp(0.5,0.5)})
            self.allsp[i] = {sp_left= sp_left,sp_right = sp_right}
            self:showAniVer7(sp_left,1)
            self:showAniVer7(sp_right,2)
        end
    end
    self:showShip()
    --奖励 排行按钮
    local function giftHandler()
		local sDialog = acPjlxRewardSmallDialog:new()
		sDialog:init(self.layerNum + 1, self.idx)
    end

    local function rankHandler()
		local sDialog = acPjlxRankSmallDialog:new()
		sDialog:init(self.layerNum + 1, self.idx)
    end

    local gift1 = G_addBtn(dialogBg, self.layerNum, ccp(self.bgSize.width - 10, 80), "", "ac_pjlx_tab1_btn_gift.png", "ac_pjlx_tab1_btn_gift.png", giftHandler, {anchorCcp=ccp(1,1), childNum=3, touchNum = 5})
    local rank1 = G_addBtn(dialogBg, self.layerNum, ccp(self.bgSize.width - 10, self.bgSize.height - 60), "", "ac_pjlx_tab1_btn_rank.png", "ac_pjlx_tab1_btn_rank.png", rankHandler, {anchorCcp=ccp(1,1), childNum=3, touchNum = 5})

    -- 底部发射按钮
    local function sendCallBack()
        local function realSwitchSubTab(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and sData.data.pjlx then
                acPjlxVoApi:updateData(sData.data.pjlx) 
                if self.curBuyNum1 > 0 and self.curBuyNum2 > 0 then
                    if vo and vo.version == 5 or vo.version == 6 then
                        self:addLeftEff()
                    else
                        if vo.version == 9 then
                            local del1 = CCDelayTime:create(0.2)
                            local eff1 = CCCallFunc:create(function ()
                                self:addLeftEff()
                            end)
                            local eff2 = CCCallFunc:create(function ()
                                self:addRightEff()
                            end)
                            local arr = CCArray:create()
                            arr:addObject(eff1)
                            arr:addObject(del1)
                            arr:addObject(eff2)
                            local seq = CCSequence:create(arr)
                            self.dialogLayer:runAction(seq)
                        else
                            self:addRightEff()
                            self:addLeftEff()
                        end
                    end
                elseif self.curBuyNum1 > 0 and self.curBuyNum2 <= 0 then
                    self:addLeftEff()
                elseif self.curBuyNum1 <= 0 and self.curBuyNum2 > 0 then
                    self:addRightEff()
                end
        
                for k,v in pairs(self.slidertb) do
                    if k == 1 then 
                        if v and tolua.cast(v,"LuaCCControlSlider") then
                            if vo.version == 3 then
                                v:setMaximumValue(vo.pjlx_a4)
                            elseif vo.version == 4 then
                                v:setMaximumValue(vo.pjlx_a7)
                            elseif vo.version == 5 or vo.version == 6 then
                                v:setMaximumValue(vo.pjlx_a10)
                            elseif vo.version == 7 then
                                v:setMaximumValue(vo.pjlx_a13)
                            elseif vo.version == 8 then
                                v:setMaximumValue(vo.pjlx_a16)
                            elseif vo.version == 9 then
                                v:setMaximumValue(vo.pjlx_a19)
                            elseif vo.version == 10 then
                                v:setMaximumValue(vo.pjlx_a22)
                            elseif vo.version == 11 then
                                v:setMaximumValue(vo.pjlx_a25)
                            else
                                v:setMaximumValue(vo.pjlx_a1)
                            end
                        end
                    else
                        if v and tolua.cast(v,"LuaCCControlSlider") then
                            if vo.version == 3 then
                                v:setMaximumValue(vo.pjlx_a5)
                            elseif vo.version == 4 then
                                v:setMaximumValue(vo.pjlx_a8)
                            elseif vo.version == 5 or vo.version == 6 then
                                v:setMaximumValue(vo.pjlx_a11)
                            elseif vo.version == 7 then
                                v:setMaximumValue(vo.pjlx_a14)
                            elseif vo.version == 8 then
                                v:setMaximumValue(vo.pjlx_a17)
                            elseif vo.version == 9 then
                                v:setMaximumValue(vo.pjlx_a20)
                            elseif vo.version == 10 then
                                v:setMaximumValue(vo.pjlx_a23)
                            elseif vo.version == 11 then
                                v:setMaximumValue(vo.pjlx_a26)
                            else
                                v:setMaximumValue(vo.pjlx_a2)
                            end
                        end
                    end
                end
                FormatItem2(sData.data.pjlx.reward, true ,true)
                if self.callback then
                    self.callback()
                end
                --self:close()
            end
        end
        local paramL = {pjlx_a1=self.curBuyNum1,pjlx_a2=self.curBuyNum2}
        if vo and vo.version == 3 then
            paramL = {pjlx_a4=self.curBuyNum1,pjlx_a5=self.curBuyNum2}
        end
        if vo and vo.version == 4 then
            paramL = {pjlx_a7=self.curBuyNum1,pjlx_a8=self.curBuyNum2}
        end
        if vo and vo.version == 5 or vo.version == 6 then
            paramL = {pjlx_a10=self.curBuyNum1,pjlx_a11=self.curBuyNum2}
        end
        if vo and vo.version == 7 then
            paramL = {pjlx_a13=self.curBuyNum1,pjlx_a14=self.curBuyNum2}
        end
        if vo and vo.version == 8 then
            paramL = {pjlx_a16=self.curBuyNum1,pjlx_a17=self.curBuyNum2}
        end
        if vo and vo.version == 9 then
            paramL = {pjlx_a19=self.curBuyNum1,pjlx_a20=self.curBuyNum2}
        end
        if vo and vo.version == 10 then
            paramL = {pjlx_a22=self.curBuyNum1,pjlx_a23=self.curBuyNum2}
        end
        if vo and vo.version == 11 then
            paramL = {pjlx_a25=self.curBuyNum1,pjlx_a26=self.curBuyNum2}
        end
        socketHelper:pjlx_donate(paramL,self.idx,realSwitchSubTab)
    end
    local btnStr = getlocal("ac_pjlx_dapao_send")
    if vo and vo.version >= 5 then
        btnStr = getlocal("ac_pjlx_sdBtnSend_v"..vo.version)
        if vo.version == 6 then
            btnStr = getlocal("ac_pjlx_sdBtnSend_v5")
        end
    end
    self.sendbtn = G_addBtn(dialogBg, self.layerNum, ccp(self.bgSize.width/2, 60), btnStr, "newUI_btn4.png", "newUI_btn4.png", sendCallBack, {anchorCcp=ccp(0.5,0.5)})

    --左右两个按钮
    local function leftCallBack()
        self.idx = self.idx - 1
        if self.idx < 1 then
            self.idx = 1
        end
        self:showShip()
        local subTitleStr = getlocal("ac_pjlx_small_title_"..self.idx)
        if vo and vo.version == 5 or  vo.version == 6 then
            local vs = 5
            subTitleStr = getlocal("ac_pjlx_v"..vs.."_small_title_"..self.idx)
            local str = "ac_pjlx_v5_shipSp_"..self.idx..".png"
            if vo.version == 6 then
                str = "ac_pjlx_v6_shipSp_"..self.idx..".png"
            end
            if self.shipIcon then
                self.shipIcon:removeFromParentAndCleanup(true)
                self.shipIcon = nil
                self.shipIcon=G_addSp(topbg, ccp(G_getW(topbg)/2, 158), str, {anchorCcp=ccp(0.5,0.5), childNum=1})

            end
        elseif vo.version >= 8 then
            subTitleStr = getlocal("ac_pjlx_v"..vo.version.."_small_title_"..self.idx)
        end

        self.smalltitlelb:setString(subTitleStr)
    end
    G_addBtn(dialogBg, self.layerNum, ccp(30, 360), "", "ac_pjlx_dapao_arrow.png", "ac_pjlx_dapao_arrow.png", leftCallBack, {anchorCcp=ccp(0.5,0.5)})
    local function rightCallBack()
        self.idx = self.idx + 1
        if self.idx > 4 then
            self.idx = 4
        end
        self:showShip()
        local subTitleStr = getlocal("ac_pjlx_small_title_"..self.idx)
        if vo and vo.version == 5 or vo.version == 6 then
            local vs = 5 
            subTitleStr = getlocal("ac_pjlx_v"..vs.."_small_title_"..self.idx)
            if self.shipIcon then
                self.shipIcon:removeFromParentAndCleanup(true)
                self.shipIcon = nil
                self.shipIcon=G_addSp(topbg, ccp(G_getW(topbg)/2, 158), "ac_pjlx_v"..vo.version.."_shipSp_"..self.idx..".png", {anchorCcp=ccp(0.5,0.5), childNum=1})
            end
        elseif vo.version >= 8 then
            subTitleStr = getlocal("ac_pjlx_v"..vo.version.."_small_title_"..self.idx)
        end
        self.smalltitlelb:setString(subTitleStr)

    end
    local rightbtn = G_addBtn(dialogBg, self.layerNum, ccp(self.bgSize.width- 30, 360), "", "ac_pjlx_dapao_arrow.png", "ac_pjlx_dapao_arrow.png", rightCallBack, {anchorCcp=ccp(0.5,0.5)})
    rightbtn:setRotation(180)
    if vo.version == 3 then
        self:initSlider(self.bgLayer, vo.pjlx_a4, 190, 1)
        self:initSlider(self.bgLayer, vo.pjlx_a5, 130, 2)
    elseif vo.version == 4 then
        self:initSlider(self.bgLayer, vo.pjlx_a7, 190, 1)
        self:initSlider(self.bgLayer, vo.pjlx_a8, 130, 2)
    elseif vo.version == 5 or vo.version == 6 then
        self:initSlider(self.bgLayer, vo.pjlx_a10, 190, 1)
        self:initSlider(self.bgLayer, vo.pjlx_a11, 130, 2)
    elseif vo.version == 7 then
        self:initSlider(self.bgLayer, vo.pjlx_a13, 190, 1)
        self:initSlider(self.bgLayer, vo.pjlx_a14, 130, 2)
    elseif vo.version == 8 then
        self:initSlider(self.bgLayer, vo.pjlx_a16, 190, 1)
        self:initSlider(self.bgLayer, vo.pjlx_a17, 130, 2)
    elseif vo.version == 9 then
        self:initSlider(self.bgLayer, vo.pjlx_a19, 190, 1)
        self:initSlider(self.bgLayer, vo.pjlx_a20, 130, 2)
    elseif vo.version == 10 then
        self:initSlider(self.bgLayer, vo.pjlx_a22, 190, 1)
        self:initSlider(self.bgLayer, vo.pjlx_a23, 130, 2)
    elseif vo.version == 11 then
        self:initSlider(self.bgLayer, vo.pjlx_a25, 190, 1)
        self:initSlider(self.bgLayer, vo.pjlx_a26, 130, 2)
    else
        self:initSlider(self.bgLayer, vo.pjlx_a1, 190, 1)
        self:initSlider(self.bgLayer, vo.pjlx_a2, 130, 2)
    end
    self:refreshDrawBtn()
end

function acPjlxShowDialog:initSlider(cell,maxNum,sy,idx)
    local vo=acPjlxVoApi:getAcVo()
    local cfg=vo.acCfg
    local minNum=0
    self["curBuyNum"..idx] = maxNum

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self["costLb"..idx] then
            self["curBuyNum"..idx]=count
            self["costLb"..idx]:setString(count)

            local num=self.curBuyNum1*cfg.getScore[1] + self.curBuyNum2*cfg.getScore[2]

            self:refreshDrawBtn()
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png");
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue(maxNum);
    slider:setValue(maxNum);
    slider:setPosition(ccp(self.bgSize.width*0.5-30,sy))
    cell:addChild(slider,2)
    slider:setScaleX(0.7)

    self.slidertb[idx] = slider

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5+35,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    cell:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5-30,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    cell:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local goldStr = "acPjlx_item"..idx..".png"
    if vo.version == 3 then
        goldStr = "acPjlx_item"..(idx+3)..".png"
    end
    if vo.version == 4 then
        goldStr = "acPjlx_item"..(idx+6)..".png"
    end
    if vo.version == 5 or vo.version == 6  then
        goldStr = "acPjlx_item"..(idx+9)..".png"
    end
    if vo.version == 7 then
        goldStr = "acPjlx_item"..(idx+12)..".png"
    end
    if vo.version == 8 then
        goldStr = "acPjlx_item"..(idx+15)..".png"
    end
    if vo.version == 9 then
        goldStr = "acPjlx_item"..(idx+18)..".png"
    end
    if vo.version == 10 then
        goldStr = "acPjlx_item"..(idx+21)..".png"
    end
    if vo.version == 11 then
        goldStr = "acPjlx_item"..(idx+24)..".png"
    end

    local goldIcon = CCSprite:createWithSpriteFrameName(goldStr)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setScale(0.5)
    goldIcon:setPosition(20,dy)
    cell:addChild(goldIcon)

    local bgSp = CCSprite:createWithSpriteFrameName("ac_pjlx_dapao_numbg.png");
    bgSp:setAnchorPoint(ccp(0,0.5));
    bgSp:setPosition(410,dy);
    cell:addChild(bgSp);

    local costLb = GetTTFLabel(maxNum, 25)
    costLb:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:addChild(costLb)
    costLb:setPosition(bgSp:getContentSize().width/2, bgSp:getContentSize().height*0.5)
    self["costLb"..idx]=costLb
end

function acPjlxShowDialog:refreshDrawBtn()
    if (self.curBuyNum1 > 0 or self.curBuyNum2 > 0) --[[and acPjlxVoApi:isOver()==false--]] then
        self.sendbtn:setEnabled(true)
    else
        self.sendbtn:setEnabled(false)
    end
end


function acPjlxShowDialog:showShip()
    local vo = acPjlxVoApi:getAcVo()
    if self.allsp ~= nil and #self.allsp >= 10 and vo.version ==1 then
        self.allsp[1]:setVisible(self.idx == 1)
        self.allsp[2]:setVisible(self.idx == 1)
        self.allsp[3]:setVisible(self.idx == 1)
        self.allsp[4]:setVisible(self.idx == 2)
        self.allsp[5]:setVisible(self.idx == 2)
        self.allsp[6]:setVisible(self.idx == 3)
        self.allsp[7]:setVisible(self.idx == 3)
        self.allsp[8]:setVisible(self.idx == 4)
        self.allsp[9]:setVisible(self.idx == 4)
        self.allsp[10]:setVisible(self.idx == 4)
    elseif self.allsp ~= nil and #self.allsp >= 4 and vo.version ==2 then
        self.allsp[1]:setVisible(self.idx == 1)
        self.allsp[2]:setVisible(self.idx == 2)
        self.allsp[3]:setVisible(self.idx == 3)
        self.allsp[4]:setVisible(self.idx == 4)
    elseif self.allsp ~= nil and #self.allsp >= 4 and vo.version ==3 then
        self.allsp[1]:setVisible(self.idx == 1)
        self.allsp[2]:setVisible(self.idx == 2)
        self.allsp[3]:setVisible(self.idx == 3)
        self.allsp[4]:setVisible(self.idx == 4)
    elseif self.allsp ~= nil and #self.allsp >= 4 and vo.version ==4 then
        self.allsp[1]:setVisible(self.idx == 1)
        self.allsp[2]:setVisible(self.idx == 2)
        self.allsp[3]:setVisible(self.idx == 3)
        self.allsp[4]:setVisible(self.idx == 4)
    elseif self.allsp ~= nil and #self.allsp == 4 and (vo.version ==7 or vo.version == 8 or vo.version == 9 or vo.version == 10 or vo.version == 11) then
        for key, value in pairs(self.allsp) do
            value.sp_left:setVisible(self.idx == key)
            value.sp_right:setVisible(self.idx == key)
        end
    end
end
function acPjlxShowDialog:showAni(sp)
    local stx = sp:getPositionX()
    local sty = sp:getPositionY()
    local delay = CCDelayTime:create(math.random(1,3))
    local mvTo1=CCMoveTo:create(2,ccp(stx , sty + 6))
    local mvTo2=CCMoveTo:create(2,ccp(stx , sty - 6))
    local mvTo3=CCMoveTo:create(2,ccp(stx , sty - 3))
    local mvTo4=CCMoveTo:create(2,ccp(stx , sty + 3))

    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(mvTo1)
    acArr:addObject(mvTo2)
    acArr:addObject(mvTo3)
    acArr:addObject(mvTo4)
    local seq=CCSequence:create(acArr)
    local repeatForever = CCRepeatForever:create(seq)
    sp:runAction(repeatForever)
end

function acPjlxShowDialog:showAniVer7(sp,type)
    local mvTo1=CCMoveBy:create(1.5,ccp(0,-2))
    local mvTo2=CCMoveBy:create(1.5,ccp(0,2))
    local rota1=CCRotateTo:create(0.8,1)
    local rota2=CCRotateTo:create(1.4,-1)
    local rota3=CCRotateTo:create(0.8,0)
    local carray=CCArray:create()
    carray:addObject(mvTo1)
    carray:addObject(rota1)
    -- carray:addObject(rota1)
    -- carray:addObject(rota2)
    -- carray:addObject(rota3)
    local carray1=CCArray:create()
    carray1:addObject(mvTo2)
    carray1:addObject(rota2)
    carray1:addObject(rota3)
    local spawn1=CCSpawn:create(carray)
    local spawn2=CCSpawn:create(carray1)
    local seq = CCSequence:createWithTwoActions(spawn1,spawn2)
    -- local seq = G_getActionSequence({spawn})
    sp:runAction(CCRepeatForever:create(seq))
end

function acPjlxShowDialog:addRightEff()
    if self.dialogLayer and tolua.cast(self.dialogLayer,"CCLayer") then
        local vo=acPjlxVoApi:getAcVo()
        local cfg=vo.acCfg
        if vo.version == 3 then
            local hua = G_addOneEff(self.dialogLayer,ccp(537.5,G_isIPad(G_SH-460,G_SH-548)),6,"ac_pjlx_khAnim",{anchorCcp=ccp(0.5,0.5),childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=false})
            local del1 = CCDelayTime:create(0.2)
            local del2 = CCDelayTime:create(0.3)
            local del3 = CCDelayTime:create(1)
            local cb = CCCallFunc:create(function ()
                G_addOneEff(hua,ccp(0,0),10,"ac_pjlx_khEff",{anchorCcp=ccp(0,0), blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true})
            end)
            local cb1 = CCCallFunc:create(function ()
                G_addOneEff(hua,ccp(0,0),10,"ac_pjlx_star",{anchorCcp=ccp(0,0), blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true})
            end)
            local cb2 = CCCallFunc:create(function ()
                hua:removeFromParentAndCleanup(true)
            end)
            local arr = CCArray:create()
            arr:addObject(del1)
            arr:addObject(cb)
            arr:addObject(cb1)
            arr:addObject(del2)
            arr:addObject(cb)
            arr:addObject(cb1)
            arr:addObject(del3)
            arr:addObject(cb2)
            local seq = CCSequence:create(arr)
            hua:runAction(seq)
        elseif vo.version == 4 then
            local del1 = CCDelayTime:create(0.6)
            local del2 = CCDelayTime:create(0.6)
            local eff1 = CCCallFunc:create(function ()
                G_addOneEff(self.bgLayer,ccp(85,self.bgSize.height-126),12,"ac_pjlx_yh2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end)
            local eff2 = CCCallFunc:create(function ()
                G_addOneEff(self.bgLayer,ccp(184,self.bgSize.height-219),12,"ac_pjlx_yh2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end)
            local eff3 = CCCallFunc:create(function ()
                G_addOneEff(self.bgLayer,ccp(411,self.bgSize.height-120),12,"ac_pjlx_yh2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end)
            local arr = CCArray:create()
            arr:addObject(eff1)
            arr:addObject(del1)
            arr:addObject(eff2)
            arr:addObject(del2)
            arr:addObject(eff3)
            local seq = CCSequence:create(arr)
            self.dialogLayer:runAction(seq)
        elseif vo.version == 5 or vo.version == 6 then
            local y = 130
            if vo.version == 6 then
                y = 173
            end
            local lightSp = G_addOneEff(self.bgLayer,ccp(self.bgSize.width/2-10, self.bgSize.height-y),9,"ac_pjlx_lghtY_",{anchorCcp=ccp(0.5,0.5),childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true,startIdx=0})
        elseif vo.version == 7 or vo.version == 8 then
            local dd1 = G_addOneEff(self.dialogLayer,ccp(G_SW /2,G_SH - 740),8,"ac_pjlx_v7_eff_dd2_",{delayTime1 = 0.2,startIdx = 0,childNum=5,rotation = -75,scale = 0.9,anchorCcp=ccp(46 / 600 ,100/ 200),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            dd1:setScaleY(-1)
            local mz1 = G_addOneEff(self.dialogLayer,ccp(393,G_SH - 452),10,"ac_pjlx_v7_eff_mz1_",{delayTime1 = 0.6,startIdx = 0,childNum=5,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            
            local dd2 = G_addOneEff(self.dialogLayer,ccp(G_SW /2,G_SH - 740),8,"ac_pjlx_v7_eff_dd1_",{delayTime1 = 0.4,startIdx = 0,childNum=5,rotation = -65,scale = 1,anchorCcp=ccp(46 / 600 ,100/ 200),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            dd2:setScaleY(-1)
            local mz2 = G_addOneEff(self.dialogLayer,ccp(468,G_SH - 435),10,"ac_pjlx_v7_eff_mz1_",{delayTime1 = 0.8,startIdx = 0,childNum=5,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            
            local dd3 = G_addOneEff(self.dialogLayer,ccp(G_SW /2,G_SH - 740),8,"ac_pjlx_v7_eff_dd2_",{delayTime1 = 0.8,startIdx = 0,childNum=5,rotation = -85,scale = 0.8,anchorCcp=ccp(46 / 600 ,100/ 200),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            dd3:setScaleY(-1)
            local mz3 = G_addOneEff(self.dialogLayer,ccp(338,G_SH - 475),10,"ac_pjlx_v7_eff_mz1_",{delayTime1 = 1.2,startIdx = 0,childNum=5,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
        elseif vo.version == 9 then
            local reff = G_addOneEff(self.bgLayer,ccp(370,self.bgSize.height-126),6,"ac_pjlx_v9_eff_",{startIdx=0,anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            reff:setRotation(25)
        elseif vo.version == 10 then
            local function cb1()
                G_addOneEff(self.bgLayer,ccp(355,self.bgSize.height-175-25), 10, "ac_pjlx_v10_eff_bomb_", {delay = 0.1, scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=10, isOne=true})
            end
            G_addOneEff(self.bgLayer,ccp(490,self.bgSize.height-175), 4, "ac_pjlx_v10_eff2_", {delay = 0.1, scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=10, isOne=true, callBack=cb1})
        elseif vo.version == 11 then
            G_addOneEff(self.bgLayer,ccp(440,self.bgSize.height-175), 20, "ac_pjlx_v11_eff_2_", {delay=0.1, scale=1, isblend=false, childNum=10, isOne=true})
        else
            local rightPao1 = G_addSp(self.dialogLayer, ccp(680, 750- G_isIPad(90,0)), "ac_pjlx_pao_lv.png", {anchorCcp=ccp(0.5,0.5),childNum=5,})
            local function eff1()
                G_addOneEff(self.dialogLayer, ccp(380, 620- G_isIPad(90,0)), 10, "ac_pjlx_right_bao_", {startIdx = 1,isOne = true,delay = 0.1,  childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end  
            local mvTo1 = CCMoveTo:create(0.5,ccp(380, 620- G_isIPad(90,0))) 
            local scaleto1 = CCScaleTo:create(0.5,0.3) 
            local fadeOut1 = CCFadeOut:create(0.2)   
            local effcallFunc1=CCCallFunc:create(eff1) 
            local spwanArr1=CCArray:create()
            spwanArr1:addObject(mvTo1)
            spwanArr1:addObject(scaleto1)
            local swpanAc1 = CCSpawn:create(spwanArr1)
            local acArr1 = CCArray:create()
            acArr1:addObject(swpanAc1)
            acArr1:addObject(fadeOut1)
            acArr1:addObject(effcallFunc1)
            local seq1=CCSequence:create(acArr1) 
            local function removeCallFunc1()
                if rightPao1 and tolua.cast(rightPao1,"CCSprite") then
                    rightPao1:removeFromParentAndCleanup(true)
                end
            end
            local callFunc1=CCCallFunc:create(removeCallFunc1) 
            --2
            local rightPao2 = G_addSp(self.dialogLayer, ccp(720, 750- G_isIPad(90,0)), "ac_pjlx_pao_lv.png", {anchorCcp=ccp(0.5,0.5),childNum=5,})
            local function eff2()
                G_addOneEff(self.dialogLayer, ccp(440, 660- G_isIPad(90,0)), 10, "ac_pjlx_right_bao_", {startIdx = 1,isOne = true,delay = 0.1,  childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end 
            local del2 = CCDelayTime:create(0.4) 
            local mvTo2 = CCMoveTo:create(0.5,ccp(440, 660- G_isIPad(90,0))) 
            local scaleto2 = CCScaleTo:create(0.5,0.3) 
            local fadeOut2 = CCFadeOut:create(0.2)   
            local effcallFunc2=CCCallFunc:create(eff2) 
            local spwanArr2=CCArray:create()
            spwanArr2:addObject(mvTo2)
            spwanArr2:addObject(scaleto2)
            local swpanAc2 = CCSpawn:create(spwanArr2)
            local acArr2 = CCArray:create()
            acArr2:addObject(del2)
            acArr2:addObject(swpanAc2)
            acArr2:addObject(fadeOut2)
            acArr2:addObject(effcallFunc2)
            local seq2=CCSequence:create(acArr2) 
            local function removeCallFunc2()
                if rightPao2 and tolua.cast(rightPao2,"CCSprite") then
                    rightPao2:removeFromParentAndCleanup(true)
                end
            end
            local callFunc2=CCCallFunc:create(removeCallFunc2) 
            --3
            local rightPao3 = G_addSp(self.dialogLayer, ccp(680, 750- G_isIPad(90,0)), "ac_pjlx_pao_lv.png", {anchorCcp=ccp(0.5,0.5),childNum=5,})
            local function eff3()
                G_addOneEff(self.dialogLayer, ccp(460, 640- G_isIPad(90,0)), 10, "ac_pjlx_water_", {startIdx = 1,isOne = true,delay = 0.1,  childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end  
            local del3 = CCDelayTime:create(0.6)
            local mvTo3 = CCMoveTo:create(0.5,ccp(460, 640- G_isIPad(90,0))) 
            local scaleto3 = CCScaleTo:create(0.5,0.3) 
            local fadeOut3 = CCFadeOut:create(0.2)   
            local effcallFunc3=CCCallFunc:create(eff3) 
            local spwanArr3=CCArray:create()
            spwanArr3:addObject(mvTo3)
            spwanArr3:addObject(scaleto3)
            local swpanAc3 = CCSpawn:create(spwanArr3)
            local acArr3 = CCArray:create()
            acArr3:addObject(del3)
            acArr3:addObject(swpanAc3)
            acArr3:addObject(fadeOut3)
            acArr3:addObject(effcallFunc3)
            local seq3=CCSequence:create(acArr3) 
            local function removeCallFunc3()
                if rightPao3 and tolua.cast(rightPao3,"CCSprite") then
                    rightPao3:removeFromParentAndCleanup(true)
                end
            end
            local callFunc3=CCCallFunc:create(removeCallFunc3) 
            --4
            local rightPao4 = G_addSp(self.dialogLayer, ccp(770, 790- G_isIPad(90,0)), "ac_pjlx_pao_lv.png", {anchorCcp=ccp(0.5,0.5),childNum=5,})
            local function eff4()
                G_addOneEff(self.dialogLayer, ccp(550, 700- G_isIPad(90,0)), 10, "ac_pjlx_right_bao_", {startIdx = 1,isOne = true,delay = 0.1,  childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end  
            local del4 = CCDelayTime:create(0.8)
            local mvTo4 = CCMoveTo:create(0.5,ccp(550, 700- G_isIPad(90,0))) 
            local scaleto4 = CCScaleTo:create(0.5,0.3) 
            local fadeOut4 = CCFadeOut:create(0.2)   
            local effcallFunc4=CCCallFunc:create(eff4) 
            local spwanArr4=CCArray:create()
            spwanArr4:addObject(mvTo4)
            spwanArr4:addObject(scaleto4)
            local swpanAc4 = CCSpawn:create(spwanArr4)
            local acArr4 = CCArray:create()
            acArr4:addObject(del4)
            acArr4:addObject(swpanAc4)
            acArr4:addObject(fadeOut4)
            acArr4:addObject(effcallFunc4)
            local seq4=CCSequence:create(acArr4) 
            local function removeCallFunc4()
                if rightPao4 and tolua.cast(rightPao4,"CCSprite") then
                    rightPao4:removeFromParentAndCleanup(true)
                end
            end
            local callFunc4=CCCallFunc:create(removeCallFunc4) 


            rightPao1:runAction(G_getActionSequence({seq1,CCDelayTime:create(1),callFunc1}))
            rightPao2:runAction(G_getActionSequence({seq2,CCDelayTime:create(1),callFunc2}))
            rightPao3:runAction(G_getActionSequence({seq3,CCDelayTime:create(1),callFunc3}))
            rightPao3:runAction(G_getActionSequence({seq4,CCDelayTime:create(1),callFunc4}))
        end
    end
end

function acPjlxShowDialog:addLeftEff()
    if self.dialogLayer and tolua.cast(self.dialogLayer,"CCLayer") then
        local vo=acPjlxVoApi:getAcVo()
        local cfg=vo.acCfg
        if vo.version == 3 then
            local dianzan = G_addOneEff(self.dialogLayer,ccp(102.5,G_isIPad(G_SH-460,G_SH-548)),6,"ac_pjlx_dzAnim",{anchorCcp=ccp(0.5,0.5),childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=false})
            local del1 = CCDelayTime:create(0.2)
            local del2 = CCDelayTime:create(0.3)
            local del3 = CCDelayTime:create(0.25)
            local del4 = CCDelayTime:create(0.8)
            local cb = CCCallFunc:create(function ()
                local pic = G_addSp(dianzan,ccp(0,0),"ac_pjlx_dzAnim6.png",{anchorCcp=ccp(0,0)})
                local scale = CCScaleTo:create(1.5,0.5)
                local fade = CCFadeOut:create(0.5)
                local spawn = CCSpawn:createWithTwoActions(scale,fade)
                pic:runAction(spawn)
            end)
            local cb1 = CCCallFunc:create(function ()
                G_addOneEff(dianzan,ccp(0,0),10,"ac_pjlx_star",{anchorCcp=ccp(0,0), blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true})
            end)
            local cb2 = CCCallFunc:create(function ()
                dianzan:removeFromParentAndCleanup(true)
            end)
            local arr = CCArray:create()
            arr:addObject(del1)
            arr:addObject(cb)
            arr:addObject(cb1)
            arr:addObject(del2)
            arr:addObject(cb)
            arr:addObject(cb1)
            arr:addObject(del3)
            arr:addObject(cb)
            arr:addObject(del4)
            arr:addObject(cb2)
            local seq = CCSequence:create(arr)
            dianzan:runAction(seq)
        elseif vo.version == 4 then
            local del1 = CCDelayTime:create(0.5)
            local del2 = CCDelayTime:create(0.5)
            local eff1 = CCCallFunc:create(function ()
                G_addOneEff(self.bgLayer,ccp(85,self.bgSize.height-126),10,"ac_pjlx_yh1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end)
            local eff2 = CCCallFunc:create(function ()
                G_addOneEff(self.bgLayer,ccp(184,self.bgSize.height-219),10,"ac_pjlx_yh1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end)
            local eff3 = CCCallFunc:create(function ()
                G_addOneEff(self.bgLayer,ccp(411,self.bgSize.height-120),10,"ac_pjlx_yh1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end)
            local arr = CCArray:create()
            arr:addObject(eff1)
            arr:addObject(del1)
            arr:addObject(eff2)
            arr:addObject(del2)
            arr:addObject(eff3)
            local seq = CCSequence:create(arr)
            self.dialogLayer:runAction(seq)
        elseif vo.version == 5 or vo.version == 6 then
            local y = 130
            if vo.version == 6 then
                y = 173
            end
            local lightSp = G_addOneEff(self.bgLayer,ccp(self.bgSize.width/2-10, self.bgSize.height-y),9,"ac_pjlx_lghtB_",{anchorCcp=ccp(0.5,0.5),childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true,startIdx=0})
        elseif vo.version == 7 or vo.version == 8 then
            --攻击1次
            -- local dd1 = G_addOneEff(self.dialogLayer,ccp(G_SW /2,G_SH - 740),8,"ac_pjlx_v7_eff_dd1_",{childNum=5,rotation = -100,scale = 0.9,anchorCcp=ccp(46 / 600 ,100/ 200),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            -- G_DelayTime(self.dialogLayer,function() 
            --     local mz1 = G_addOneEff(self.dialogLayer,ccp(272,G_SH - 445),10,"ac_pjlx_v7_eff_mz1_",{childNum=5,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            -- end)
            --攻击10次
            local dd1 = G_addOneEff(self.dialogLayer,ccp(G_SW /2,G_SH - 740),8,"ac_pjlx_v7_eff_dd1_",{startIdx = 0,childNum=5,rotation = -90,scale = 0.95,anchorCcp=ccp(46 / 600 ,100/ 200),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            local mz1 = G_addOneEff(self.dialogLayer,ccp(320,G_SH - 420),10,"ac_pjlx_v7_eff_mz1_",{delayTime1 = 0.4,startIdx = 0,childNum=5,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            local dd2 = G_addOneEff(self.dialogLayer,ccp(G_SW /2,G_SH - 740),8,"ac_pjlx_v7_eff_dd1_",{delayTime1 = 0.4,startIdx = 0,childNum=5,rotation = -120,scale = 0.9,anchorCcp=ccp(46 / 600 ,100/ 200),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            local mz2 = G_addOneEff(self.dialogLayer,ccp(168,G_SH - 480),10,"ac_pjlx_v7_eff_mz1_",{delayTime1 = 0.8,startIdx = 0,childNum=5,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            local dd3 = G_addOneEff(self.dialogLayer,ccp(G_SW /2,G_SH - 740),8,"ac_pjlx_v7_eff_dd2_",{delayTime1 = 0.6,startIdx = 0,childNum=5,rotation = -105,scale = 0.9,anchorCcp=ccp(46 / 600 ,100/ 200),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
            local mz3 = G_addOneEff(self.dialogLayer,ccp(245,G_SH - 445),10,"ac_pjlx_v7_eff_mz1_",{delayTime1 = 1.0,startIdx = 0,childNum=5,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne = true,isRemove=true})
        elseif vo.version == 9 then
            local leff = G_addOneEff(self.bgLayer,ccp(140,self.bgSize.height-131),6,"ac_pjlx_v9_eff_",{startIdx=0,anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            leff:setRotation(-25)
        elseif vo.version == 10 then
            local function cb1()
                G_addOneEff(self.bgLayer,ccp(165,self.bgSize.height-175-25), 10, "ac_pjlx_v10_eff_bomb_", {delay = 0.1, scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=10, isOne=true})
            end
            G_addOneEff(self.bgLayer,ccp(30,self.bgSize.height-175), 4, "ac_pjlx_v10_eff1_", {delay = 0.1, scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=10, isOne=true, callBack=cb1})
        elseif vo.version == 11 then
            G_addOneEff(self.bgLayer,ccp(120,self.bgSize.height-175), 20, "ac_pjlx_v11_eff_1_", {delay=0.1, scale=1, isblend=false, childNum=10, isOne=true})
        else
            local rightPao1 = G_addSp(self.dialogLayer, ccp(-40, 750- G_isIPad(90,0)), "ac_pjlx_eff_pao.png", {anchorCcp=ccp(0.5,0.5),childNum=5,})
            local function eff1()
                G_addOneEff(self.dialogLayer, ccp(200, 610- G_isIPad(90,0)), 10, "ac_pjlx_left_bao_", {startIdx = 1,isOne = true,delay = 0.1,  childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end  
            local mvTo1 = CCMoveTo:create(0.5,ccp(200, 610- G_isIPad(90,0))) 
            local scaleto1 = CCScaleTo:create(0.5,0.3) 
            local fadeOut1 = CCFadeOut:create(0.2)   
            local effcallFunc1=CCCallFunc:create(eff1) 
            local spwanArr1=CCArray:create()
            spwanArr1:addObject(mvTo1)
            spwanArr1:addObject(scaleto1)
            local swpanAc1 = CCSpawn:create(spwanArr1)
            local acArr1 = CCArray:create()
            acArr1:addObject(swpanAc1)
            acArr1:addObject(fadeOut1)
            acArr1:addObject(effcallFunc1)
            local seq1=CCSequence:create(acArr1) 
            local function removeCallFunc1()
                if rightPao1 and tolua.cast(rightPao1,"CCSprite") then
                    rightPao1:removeFromParentAndCleanup(true)
                end
            end
            local callFunc1=CCCallFunc:create(removeCallFunc1) 
            --2
            local rightPao2 = G_addSp(self.dialogLayer, ccp(-80, 750- G_isIPad(90,0)), "ac_pjlx_eff_pao.png", {anchorCcp=ccp(0.5,0.5),childNum=5,})
            local function eff2()
                G_addOneEff(self.dialogLayer, ccp(260, 670- G_isIPad(90,0)), 10, "ac_pjlx_left_bao_", {startIdx = 1,isOne = true,delay = 0.1,  childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end 
            local del2 = CCDelayTime:create(0.6) 
            local mvTo2 = CCMoveTo:create(0.5,ccp(260, 670- G_isIPad(90,0))) 
            local scaleto2 = CCScaleTo:create(0.5,0.3) 
            local fadeOut2 = CCFadeOut:create(0.2)   
            local effcallFunc2=CCCallFunc:create(eff2) 
            local spwanArr2=CCArray:create()
            spwanArr2:addObject(mvTo2)
            spwanArr2:addObject(scaleto2)
            local swpanAc2 = CCSpawn:create(spwanArr2)
            local acArr2 = CCArray:create()
            acArr2:addObject(del2)
            acArr2:addObject(swpanAc2)
            acArr2:addObject(fadeOut2)
            acArr2:addObject(effcallFunc2)
            local seq2=CCSequence:create(acArr2) 
            local function removeCallFunc2()
                if rightPao2 and tolua.cast(rightPao2,"CCSprite") then
                    rightPao2:removeFromParentAndCleanup(true)
                end
            end
            local callFunc2=CCCallFunc:create(removeCallFunc2) 
            --3
            local rightPao3 = G_addSp(self.dialogLayer, ccp(-40, 750- G_isIPad(90,0)), "ac_pjlx_eff_pao.png", {anchorCcp=ccp(0.5,0.5),childNum=5,})
            local function eff3()
                G_addOneEff(self.dialogLayer, ccp(340, 710- G_isIPad(90,0)), 10, "ac_pjlx_left_bao_", {startIdx = 1,isOne = true,delay = 0.1,  childNum=5, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end  
            local del3 = CCDelayTime:create(0.4)
            local mvTo3 = CCMoveTo:create(0.5,ccp(340, 710- G_isIPad(90,0))) 
            local scaleto3 = CCScaleTo:create(0.5,0.3) 
            local fadeOut3 = CCFadeOut:create(0.2)   
            local effcallFunc3=CCCallFunc:create(eff3) 
            local spwanArr3=CCArray:create()
            spwanArr3:addObject(mvTo3)
            spwanArr3:addObject(scaleto3)
            local swpanAc3 = CCSpawn:create(spwanArr3)
            local acArr3 = CCArray:create()
            acArr3:addObject(del3)
            acArr3:addObject(swpanAc3)
            acArr3:addObject(fadeOut3)
            acArr3:addObject(effcallFunc3)
            local seq3=CCSequence:create(acArr3) 
            local function removeCallFunc3()
                if rightPao3 and tolua.cast(rightPao3,"CCSprite") then
                    rightPao3:removeFromParentAndCleanup(true)
                end
            end
            local callFunc3=CCCallFunc:create(removeCallFunc3) 

            rightPao1:runAction(G_getActionSequence({seq1,CCDelayTime:create(1),callFunc1}))
            rightPao2:runAction(G_getActionSequence({seq2,CCDelayTime:create(1),callFunc2}))
            rightPao3:runAction(G_getActionSequence({seq3,CCDelayTime:create(1),callFunc3}))
        end
        
    end
end


function acPjlxShowDialog:addBoatAni(baseSp)
    local posX = baseSp:getContentSize().width*0.5
    local posY = baseSp:getContentSize().height*0.5+20
    -- local attStr = "boatSkin_s227_att_"
    local attStr = "boatSkin_s210_att_"
    
    G_addOneEffRotation(baseSp, ccp(posX, posY), 15, attStr,{delay=0.05,isblend=false},nil,0.7)
end

function acPjlxShowDialog:dispose()
    G_rp("public/acPjlx/acPjlxEff1")

    self.idx = nil 
    self.curBuyNum1 = nil
    self.curBuyNum2 = nil 
    self.smalltitlelb = nil 
    for k,v in pairs(self.allsp) do
        self.allsp[k]=nil
    end
    self.allsp=nil
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end
