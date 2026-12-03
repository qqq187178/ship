warTaleRaidSD=newSmallDialog:new()

function warTaleRaidSD:new()
    local nc={

    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function warTaleRaidSD:disposeOther()
    G_rj("public/warTale/warTale_sdBg_M.png")
    G_rj("public/warTale/warTale_raidBkg.png")
end

function warTaleRaidSD:initContent()

    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_M.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=2})
    local bgH = G_getH(bgSp)
    self.bgSprite = bgSp
    self.bgH = bgH
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=8})
    -- 标题
    self.titleLb:setVisible(false)
    local titleBg = G_addSp(bgSp, ccp(self.bgW/2, bgH-40), "warTale_sdTitleBg.png", {childNum=2,anchorCcp=ccp(0.5, 1)})
    G_addLb(titleBg, getCenterPoint(titleBg), self.titleStr, G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5)})

    -- banner
    local bkg1 = G_addSp_noPlist(self.bgSprite, "public/warTale/warTale_raidBkg.png", ccp(self.bgW/2, self.bgH - 90), {anchorCcp=ccp(0.5, 1), childNum=2})

    local cfg = warTaleVoApi:getCfg()
    local vo = warTaleVoApi:getVo()
    local nClearNum = vo.stage and #vo.stage or 0
    local lClearNum = vo.clearNum

    --玩法提示
    G_addInfoBtn(bkg1, self.layerNum, ccp(G_getW(bkg1)-40, G_getH(bkg1) - 30), 3, "warTale_raid_info",{touchNum=5, childNum=1})

    G_addLb(bkg1, ccp(15,G_getH(bkg1)-15), getlocal("warTale_raidLb1",{lClearNum}), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 1)})
    G_addLb(bkg1, ccp(15,G_getH(bkg1)-45), getlocal("warTale_raidLb2",{math.ceil(lClearNum*cfg.fastCNum)}), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 1)})
    -- if warTaleVoApi:getRaidIsUnlocked() == false then
    --     local temp,idx = warTaleVoApi:getRaidIsUnlocked()
    --     textBg1:setScaleY(1.4)
    --     textBg1:setScaleX(1.4)
    --     G_addLb(textBg, ccp(0,G_getH(textBg,true)-65), getlocal("warTale_lb38", {getlocal("warTale_subName"..idx)}), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})
    -- end

    -- 扫荡按钮
    local function btnFunc()
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                warTaleVoApi:updateData(sData.data)
                eventDispatcher:dispatchEvent("warTale.refreshLevelDialog", {})
                if sData.data.reward then

                    local rFormat  = {}
                    for k, v in pairs(sData.data.reward) do
                        local rd = FormatItem(v)
                        for kk, vv in pairs(rd) do
                            table.insert(rFormat, vv)
                        end
                    end
                    FormatItem2(rFormat,nil,true,nil,nil,nil,true)

                    for i = nClearNum, math.ceil(lClearNum*cfg.fastCNum), 1 do
                        G_dadian2("warTale_stageR_"..i, 1)
                    end
                    for kk, vv in pairs(sData.data.reward) do
                        for k, v in pairs(FormatItem(vv)) do
                            if v.type == "p" then
                                bagVoApi:addBag(tonumber(RemoveFirstChar(v.key)), tonumber(v.num))
                            end
                        end
                    end
                    warTaleVoApi:showRaidReward(sData.data.reward,self.layerNum+1)
                end
                self:close()
            end
        end	
        socketHelper:warTaleRaid(socketCallback)
    end
    local raidBtn = G_addBtn(self.bgSprite, self.layerNum, ccp(self.bgW/2, 80), getlocal("elite_challenge_raid_btn"), "warTale_btn_lottery.png", "warTale_btn_lottery.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3})
    if math.ceil(lClearNum*cfg.fastCNum) <= nClearNum then
        raidBtn:setEnabled(false)
    end

    if warTaleVoApi:getRaidIsUnlocked() == false then
        if vo.raidTime < 1 then
            raidBtn:setEnabled(false)
        end
        local templb = G_addLb(self.bgSprite, ccp(self.bgW/2, 133), getlocal("play_raid_num").." "..vo.raidTime.."/1", G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5),childNum=4,fColor=G_ColorBlack})
        if self:checkIsTW() == false then
            local function goZg()
                warTaleVoApi:showZGShopDialog(self.layerNum+1,function ()end)
                self:close()
            end
            G_addSp(self.bgSprite, ccp(self.bgW/2+G_getW(templb)/2+10, templb:getPositionY()), "warTale_buyPlus.png", {anchorCcp=ccp(0,0.5),callFun=goZg,layerNum=self.layerNum,touchNum=5})
        end
    end
end

function warTaleRaidSD:checkIsTW()
    local isTW = false
    if G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008"  or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004031" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036" 
    or G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" then
        isTW = true
    end
    return isTW
end