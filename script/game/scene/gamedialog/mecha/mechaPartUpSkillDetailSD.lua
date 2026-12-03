
-- 显示天赋技能的特殊效果介绍
mechaPartUpSkillDetailSD=newSmallDialog:new()

function mechaPartUpSkillDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function mechaPartUpSkillDetailSD:dispose()

end

function mechaPartUpSkillDetailSD:initOtherParams(params)

    if params.skillKey then
        self.skillKey = params.skillKey
    end

    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    self.titleStr = ""
end

function mechaPartUpSkillDetailSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight))
    self.conW=G_getW(self.contentBg)
    self.conH=G_getH(self.contentBg)

    local buffSp = G_addSp(self.contentBg, ccp(30, self.conH/2), mechaVoApi:getPartUpSkillIconPic(self.skillKey), {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
    local nameLb = G_addWrapLb(self.contentBg, ccp(G_getPx(buffSp)+G_getW(buffSp)+25,G_getPy(buffSp)+G_getH(buffSp)/2+50), mechaVoApi:getPartUpSkillName(self.skillKey), G_t4, 280, {fColor=ccc3(249,248,150),anchorCcp=ccp(0,1), childNum=2, lbType="left", lbTypeV="top"})
    local descLb = G_addWrapLb(self.contentBg, ccp(G_getPx(nameLb),G_getPy(nameLb)-G_getH(nameLb)-25), mechaVoApi:getPartUpSkillDesc(self.skillKey), G_getLS(20,16), 280, {anchorCcp=ccp(0,1), childNum=2, lbType="left", lbTypeV="top"})

    if G_getH(descLb)>self.dialogHeight*0.6 then
        self.dialogHeight = self.dialogHeight*0.4+G_getH(descLb)
        self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
        nameLb:setPositionY(self.dialogHeight-20)
        descLb:setPositionY(self.dialogHeight-60)
    end
end


