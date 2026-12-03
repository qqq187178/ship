
-- 显示天赋技能的特殊效果介绍
mechaTalentBuffSD=newSmallDialog:new()

function mechaTalentBuffSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function mechaTalentBuffSD:dispose()

end

function mechaTalentBuffSD:initOtherParams(params)
    if params.mechaId then
        self.mechaId = params.mechaId
    end

    if params.tid then
        self.tid = params.tid
    end

    if params.buffIdx then
        self.buffIdx = params.buffIdx
    end

    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    self.titleStr = ""
end

function mechaTalentBuffSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight))
    self.conW=G_getW(self.contentBg)
    self.conH=G_getH(self.contentBg)

    local pic = mechaVoApi:checkTalentSkillBuffActive(self.mechaId, self.tid, self.buffIdx) == true and 1 or 0
    local buffSp = G_addSp(self.contentBg, ccp(30, self.conH/2), "mecha_talent_buffIcon"..pic..".png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
    local nameLb = G_addWrapLb(self.contentBg, ccp(G_getPx(buffSp)+G_getW(buffSp)+25,G_getPy(buffSp)+G_getH(buffSp)/2+35), getlocal("mecha_talent_skillBuffName",{self.buffIdx}), G_t4, 280, {fColor=ccc3(249,248,150),anchorCcp=ccp(0,1), childNum=2, lbType="left", lbTypeV="top"})
    G_addWrapLb(self.contentBg, ccp(G_getPx(nameLb),G_getPy(nameLb)-G_getH(nameLb)-25), mechaVoApi:getTalentSkillBuffDesc(self.mechaId, self.tid, self.buffIdx), G_getLS(20,16), 280, {anchorCcp=ccp(0,1), childNum=2, lbType="left", lbTypeV="top"})
end


