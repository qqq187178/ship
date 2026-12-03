zjdmxChapterSD=newSmallDialog:new()

function zjdmxChapterSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self


    return nc
end

function zjdmxChapterSD:disposeOther()
end

function zjdmxChapterSD:initOtherParams(params)

end

function zjdmxChapterSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    self:initChapterNode()
end

function zjdmxChapterSD:initChapterNode()

    if self.bg and self.bg:getParent() then
        self.bg:removeFromParentAndCleanup(true)
        self.bg = nil
    end

    local mw,mh = 554,712
    local cfg = zjdmxVoApi:getCfg()
    local vo = zjdmxVoApi:getVo()

    local addNum = zjdmxVoApi:isToday() and 0 or cfg.chalTs
    local hasNum = vo.energy + addNum
    local canBuyLimit = cfg.bLimit - (vo.info and vo.info.b and vo.info.b[2] or 0)

    local bg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH - 180), "zjdmx_panel_bkg2.png", CCRect(5,55, 1, 1), CCSizeMake(mw,mh), { anchorCcp = ccp(0.5,1)})
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"zjdmx_panel_title_bkg.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("zjdmx_chapterBtn"),G_getLS(22,20),G_getW(titleBg), {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    local closeFunc = function()
        self:close()
    end
    G_addSp(titleBg,ccp(mw - 14,G_getH(titleBg) - 4),"zjdmx_panel_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    local subTitleBkg = G_addSp(bg,ccp(mw*0.5,mh-45),"zjdmx_chapter_titleBkg.png",{anchorCcp = ccp(0.5,1)})
    local subLb = G_addLb(subTitleBkg,G_getC(subTitleBkg),"",G_getLS(22,20), {anchorCcp=ccp(0.5,0.5)})

    local chapterMax = math.min(zjdmxVoApi:getCheckPointPassedLv(), #cfg.levelPve)
    local checkpointId, rewarded_chapterId = (vo.adventure[1] or 1)+1, (vo.adventure[2] or 0)
    if checkpointId > chapterMax then
        checkpointId = chapterMax
    end
    self.chapterId = math.max(1, self.chapterId or checkpointId)
    local chapterCfg = cfg.levelPve[self.chapterId]
    subLb:setString(getlocal("zjdmx_chapterName", {self.chapterId}))
    local banner = G_addSp(self.bg,ccp(mw*0.5,mh-90),"zjdmx_chapter_banner.png",{anchorCcp=ccp(0.5,1)})
    -- local titleBkg2 = G_addSp(banner,ccp(G_getW(banner)*0.5,G_getH(banner)-5),"zjdmx_chapter_titleBkg2.png",{anchorCcp = ccp(0.5,1)})
    -- G_addLb(titleBkg2,G_getC(titleBkg2),getlocal("zjdmx_chapterName", {self.chapterId}),G_getLS(22,20), {anchorCcp=ccp(0.5,0.5)})

    local tjLb = G_addLb(banner,ccp(0,25),getlocal("crazytank_recommondpower", {""}),G_getLS(22,20), {anchorCcp=ccp(0,0.5)})
    local zlSp = G_addSp(banner,ccp(0,25),"zjdmx_zl.png",{anchorCcp = ccp(0,0.5)})
    local zlLb = G_addLb(banner,ccp(0,25), chapterCfg.zl,G_getLS(22,20), {anchorCcp=ccp(0,0.5), fColor=ccc3(255,245,158)})
    local sx = G_getW(banner)*0.5 - G_getW(tjLb)*0.5 - G_getW(zlSp)*0.5 - G_getW(zlLb)*0.5
    tjLb:setPositionX(sx)
    zlSp:setPositionX(sx + G_getW(tjLb))
    zlLb:setPositionX(sx + G_getW(tjLb) + G_getW(zlSp) + 5)

    -- local goSpBkg=G_addScale9Sp(cellBkg, ccp(bkgW,cy), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(180, bh-2), {layerNum=self.layerNum, anchorCcp=ccp(1,0.5), touchNum=2, opacity=0, callFun=goFun, tag=kk})

    local function leftFun()
        self.chapterId = self.chapterId - 1
        if self.chapterId<1 then
            self.chapterId=1
            return
        end
        self:initChapterNode()
    end
    if self.chapterId>1 then
        local leftBtn = G_addSp(banner,ccp(40,G_getH(banner)*0.5),"zjdmx_chapter_pageBtn.png",{callFun = leftFun,layerNum = self.layerNum ,anchorCcp=ccp(0.5,0.5)})
        leftBtn:setFlipX(true)
    end

    local function rightFun()
        self.chapterId = self.chapterId + 1
        if self.chapterId>chapterMax then
            self.chapterId=chapterMax
            return
        end
        self:initChapterNode()
    end
    if self.chapterId<chapterMax then
        local rightBtn = G_addSp(banner,ccp(G_getW(banner)-40,G_getH(banner)*0.5),"zjdmx_chapter_pageBtn.png",{callFun = rightFun,layerNum = self.layerNum ,anchorCcp=ccp(0.5,0.5)})
    end

    local rewardBkg = G_addSp(self.bg,ccp(mw / 2,mh - 410),"zjdmx_chapter_rewardBkg.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(rewardBkg,ccp(G_getW(rewardBkg)*0.5, G_getH(rewardBkg)-20),getlocal("award"),G_getLS(22,20), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(158,100,42)})
    
    local midW1 = 12
    local itemW1 = 70
    local pos = G_getW(rewardBkg)*0.5
    local rd = FormatItem(chapterCfg.r,true,true)
    local num  = SizeOfTable(rd)
    local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,pos,num)
    for k,v in pairs(rd) do
        G_addItem(rewardBkg,self.layerNum + 1,ccp(posXTb[k],25 + itemW1 / 2),itemW1,v,{anchorCcp = ccp(0.5,0.5), isShowNum=true})
    end

    local vo = zjdmxVoApi:getVo()
    local addNum = zjdmxVoApi:isToday() and 0 or cfg.chalTs
    local hasNum = vo.energy + addNum
    local buyNum = vo.info.b and vo.info.b[2] or 0
    local sdMenu,sdBtn,sdLb,attMenu,attBtn,attLb
    local buyBtn2,buyLb2
    local function refrehBtnState()
        vo = zjdmxVoApi:getVo()
        addNum = zjdmxVoApi:isToday() and 0 or cfg.chalTs
        hasNum = vo.energy + addNum
        buyNum = vo.info.b and vo.info.b[2] or 0
        buyLb2:setString(getlocal("arena_numLeft",{hasNum}))

        sdMenu:setEnabled(hasNum>0 and vo.adventure[1]>=self.chapterId)
        attMenu:setEnabled(hasNum>0)
    end
    local function buyFun()
        ------购买挑战次数消耗= Floor(购买次数/bLimit)*chalC*costMult+chalC   结果向下取整
        local costNum = math.floor(math.floor((buyNum+1)/cfg.bLimit)*cfg.chalC*cfg.costMult+cfg.chalC)
        local function buyNumFun()
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    zjdmxVoApi:updateData(sData.data.zjdmx)

                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhjj_lb14"),30)
                    local gem=playerVoApi:getGems()-costNum
                    playerVoApi:setGems(gem)

                    refrehBtnState()
                end
            end

            socketHelper:zjdmx_battle_buyenergy(1,costNum,callback)
        end
        local function gotoChargeFun()
            self:close()
            G_goToDialog("gb",self.layerNum,true)
        end
        if playerVoApi:getGems()<costNum then
            zjdmxVoApi:showSureSD(self.layerNum+1, getlocal("ac_xrqd_lab24",{costNum}), gotoChargeFun)
        else
            zjdmxVoApi:showSureSD(self.layerNum+1, getlocal("zjdmx_buy_tips",{costNum}), buyNumFun)
        end
    end

    local function sdFun()
        print("sd")
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                zjdmxVoApi:updateData(sData.data.zjdmx)
                
                local vo = zjdmxVoApi:getVo()
                local addNum = zjdmxVoApi:isToday() and 0 or cfg.chalTs
                local hasNum = vo.energy + addNum
                local canBuyLimit = cfg.bLimit - (vo.info and vo.info.b and vo.info.b[2] or 0)
                buyLb2:setString(getlocal("arena_numLeft",{hasNum}))
                FormatItem2(sData.data.reward, true, true)

                require "luascript/script/game/scene/gamedialog/survivorIo/siofightResultDialog"
                local td = siofightResultDialog:new()
                local initData = {
                    layerNum = self.layerNum + 1,
                    width = G_SW,
                    height = G_SH,
                    titleStr = getlocal(""),
                    isWin = 1,
                    chapterId = self.chapterId,
                    killNum = nil,
                    dataTb = {},
                    isSd = true,
                }
                td:init(initData)
            end
        end

        -- local vo = zjdmxVoApi:getVo()
        -- local addNum = zjdmxVoApi:isToday() and 0 or cfg.chalTs
        -- local hasNum = vo.energy + addNum
        -- local canBuyLimit = cfg.bLimit - (vo.info and vo.info.b and vo.info.b[2] or 0)
        if hasNum>0 then
            socketHelper:zjdmx_battle_raid(self.chapterId,callback)
        elseif canBuyLimit>0 then
            buyFun()
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("zjdmx_buy_tips2"),30)
        end
        
    end
    sdMenu,sdBtn,sdLb = G_addBtn(self.bg, self.layerNum, ccp(mw*0.25,36), getlocal("elite_challenge_raid_btn"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", sdFun, {anchorCcp=ccp(0.5, 0)})
    sdLb:setColor(ccc3(37,57,64))

    local function attFun()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                zjdmxVoApi:updateData(sData.data.zjdmx)
                self:close()
                G_closeAllCommonDialog()
                require "luascript/script/game/scene/gamedialog/survivorIo/sioVoApi"
                sioVoApi:startGame(self.layerNum, self.chapterId)
            end
        end
        socketHelper:zjdmx_battle_start(self.chapterId,callback)
    end
    attMenu,attBtn,attLb = G_addBtn(self.bg, self.layerNum, ccp(mw*0.75,36), getlocal("alliance_challenge_fight"), "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", attFun, {anchorCcp=ccp(0.5, 0)})
    attLb:setColor(ccc3(37,57,64))
    buyLb2 = G_addLb(attMenu, ccp(G_getW(attMenu)*0.5-25, 85), getlocal("arena_numLeft",{hasNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(37,57,64)})
    buyBtn2 = G_addSp(attMenu,ccp(G_getPx(buyLb2)+G_getW(buyLb2)*0.5+5, 85),"zjdmx_plus.png",{layerNum = self.layerNum,callFun = buyFun,anchorCcp = ccp(0,0.5)})
    refrehBtnState()
end

function zjdmxChapterSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




