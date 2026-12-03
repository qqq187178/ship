zjdmxSureSD=newSmallDialog:new()

function zjdmxSureSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self


    return nc
end

function zjdmxSureSD:disposeOther()
end

function zjdmxSureSD:initOtherParams(params)
    if params then
        if params.descStr then
            self.descStr = params.descStr
        end
        if params.sureFun then
            self.sureFun = params.sureFun
        end
        if params.cancelFun then
            self.cancelFun = params.cancelFun
        end
    end
end

function zjdmxSureSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    local mw,mh = 554,400
    local cfg = zjdmxVoApi:getCfg()

    local bg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH*0.5), "zjdmx_panel_bkg2.png", CCRect(5,55, 1, 1), CCSizeMake(mw,mh), { anchorCcp = ccp(0.5,0.5)})
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"zjdmx_panel_title_bkg.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("dialog_title_prompt"),G_getLS(22,20),G_getW(titleBg), {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    local closeFunc = function()
        self:close()
    end
    G_addSp(titleBg,ccp(mw - 14,G_getH(titleBg) - 4),"zjdmx_panel_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    local descBkg = G_addSp(bg,ccp(mw*0.5,mh-66),"zjdmx_rank_descBkg.png",{anchorCcp = ccp(0.5,1)})
    descBkg:setScaleY(7)
    G_addWrapLb(bg,ccp(mw*0.5,mh*0.6),self.descStr,G_getLS(20,18), 500, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(37,57,64), lbType="center"})

    local function sdFun()
        self:close()
        if self.sureFun then
            self.sureFun()
        end
    end
    local sdMenu,sdBtn,lb = G_addBtn(self.bg, self.layerNum, ccp(mw*0.25,36), getlocal("confirm"), "zjdmx_btn_yellow.png", "zjdmx_btn_yellow.png", sdFun, {anchorCcp=ccp(0.5, 0)})
    lb:setColor(ccc3(37,57,64))
    local function attFun()
        self:close()
        if self.cancelFun then
            self.cancelFun()
        end
    end
    local attMenu,attBtn,lb = G_addBtn(self.bg, self.layerNum, ccp(mw*0.75,36), getlocal("cancel"), "zjdmx_btn_blue.png", "zjdmx_btn_blue.png", attFun, {anchorCcp=ccp(0.5, 0)})
    lb:setColor(ccc3(37,57,64))
end

