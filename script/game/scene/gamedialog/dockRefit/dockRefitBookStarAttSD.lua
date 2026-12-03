
-- 船坞改造厂 图鉴星级解锁预览
dockRefitBookStarAttSD=newSmallDialog:new()

function dockRefitBookStarAttSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function dockRefitBookStarAttSD:dispose()

end

function dockRefitBookStarAttSD:initOtherParams(params)
    
end

function dockRefitBookStarAttSD:initContent()
    
    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    G_addWrapLb(self.contentBg, ccp(self.conW/2,self.conH+20), getlocal("dockRefit_bookStarUnlock"), G_getLS(24,20), 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local posY = self.conH-5
    local cellHeight = 70
    local cfg = dockRefitVoApi:getCfg("bookList")
    for k, v in pairs(cfg) do
        local starSp = G_addSp(self.contentBg, ccp(30,posY-(k-1)*cellHeight), "dockRefit_star.png", {anchorCcp=ccp(0,1), childNum=1, scale=0.75})
        local starNumLb = G_addLb(self.contentBg, ccp(G_getPx(starSp)+G_getW(starSp)*0.75+10,G_getPy(starSp)-G_getH(starSp)*0.75/2), "x"..v.score, 20, {anchorCcp=ccp(0,0.5), childNum=1})
        local attTmp = superEquipVoApi:getEquipAttUpForShow(v.attr)
        local tmpColor = dockRefitVoApi:getBookStarNum() >= v.score and G_ColorEquipGreen or G_ColorWhite
        local posX = G_getPx(starNumLb)+G_getLS(80,50)
        for kk, vv in pairs(attTmp) do
            local attNameLb = G_addWrapLb(self.contentBg, ccp(posX,G_getPy(starNumLb)), getlocal("superEquip_attUp_"..vv[1]), G_getLS(20,15), G_getLS(70,110), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
            local diffX = kk%2 == 0 and G_getLS(0,10) or 0
            local attValueLb = G_addWrapLb(self.contentBg, ccp(G_getPx(attNameLb)+G_getW(attNameLb)+G_getLS(0,5)-diffX,G_getPy(attNameLb)), redEquipVoApi:getEffectValueStr(vv[1], vv[2], nil, nil, 6), G_getLS(20,16), G_getLS(70,50), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
            
            posX = G_getPx(attValueLb)+G_getW(attValueLb)+G_getLS(5,10)
        end
    end
end



