
-- 联合利剑 解救弹板
zjdmxHelpSD=newSmallDialog:new()

function zjdmxHelpSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function zjdmxHelpSD:disposeOther()
    G_rj("public/acLhlj/ac_lhlj_helpBg.png")
end

function zjdmxHelpSD:initOtherParams(params)
end

function zjdmxHelpSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local function closePanel()
        self:close()
    end
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {childNum = 1, layerNum=self.layerNum, anchorCcp = ccp(0.5, 0.5), opacity = 0, touchNum=3, callFun = closePanel})

    -- 底图
    local bg = G_addSp_noPlist(self.bgLayer, "public/sio/zjdmx_helpBkg.png", ccp(G_SW/2,G_SH/2), {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg

    -- 关闭按钮
    G_addSp(bg,ccp(bgW-35, bgH-34),"ac_lhlj_close3.png", {callFun = closePanel,layerNum = self.layerNum, touchNum=5 ,anchorCcp=ccp(0.5, 0.5)})

    self.cfg = zjdmxVoApi:getCfg()

    local showWord = getlocal("ac_lhlj_chapter_helpWord")
    G_addWrapLb(bg,ccp(130, bgH-96),showWord,G_getLS(27,20), 135, {fColor = ccc3(159,68,44),anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2, bold=true})

    -- 描述
    local checkpointId = zjdmxVoApi:getCheckPointPassedLv() -- 当前通关数
    local needPassId = zjdmxVoApi:getShowHelpLv() -- 需要通关的等级

    local chapterId = self.cfg.levelPve[needPassId].level
    local getImgId = self.cfg.getImage
    local imgName = ""

    local cfg = armyUniformCfg.imageList[getImgId]
	if cfg and cfg.unlockProp then
		local propTb = FormatItem(cfg.unlockProp,nil,true)
		if propTb and propTb[1] then
			imgName = propTb[1].name
		end
	end


    local descStr1 = getlocal("zjdmx_chapter_helpDesc1", {chapterId, imgName})
    local descStr2 = getlocal("ac_lhlj_chapter_helpDesc2", {imgName, imgName})

    local descLb1 = G_addWrapLb(bg,ccp(bgW/2, G_getLS(150, 190)),descStr1,G_getLS(18,16), bgW-40, {fColor = ccc3(255,236,133),anchorCcp=ccp(0.5, 0), lbType="center", childNum=2})
    local descLb2 = G_addWrapLb(bg,ccp(bgW/2, descLb1:getPositionY() - 10),descStr2,G_getLS(16,16), bgW-40, {anchorCcp=ccp(0.5, 1), lbType="center", childNum=2})

    -- 前往按钮
    local btnY = 80
    local function getFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        if not zjdmxVoApi:checkFuncOpen(3) then
            do return end
        end

        zjdmxVoApi:showChapterSD(self.layerNum+1)
        self:close()
    end
    local btnStr = getlocal("jumpButton")
    local btnPic = "ac_lhlj_btn_yellow.png"
    local btnGet = G_addBtn(self.panelBg, self.layerNum, ccp(self.bgW/2, btnY), btnStr, btnPic, btnPic, getFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=5, fsize=G_getLS(20, 18), lbTag=111})
    local btnLb = tolua.cast(btnGet:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(51, 51, 51))
    end
end