aiTroopsAiTJDialog = smallDialog:new()
function aiTroopsAiTJDialog:new(type)

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 640
    nc.thisH = 600
    nc.type=type
    
    return nc
end

function aiTroopsAiTJDialog:init(layerNum, callBack)
    
    self.layerNum = layerNum+10
    self.callBack=callBack

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    self.bgLayer,self.dialogLayer=G_getSmallDialogBase(640, self.thisH, "aiTroops_lb57", close, self.layerNum, 9)
    

    
    self.allJbTb=AITroopsFleetVoApi:getTroops3(self.type)
    self:initTableView()
    
    self:show()
end

--设置对话框里的tableView
function aiTroopsAiTJDialog:initTableView()
    self.tvW=self.thisW
    self.tvH=160
    self.tvLen=#self.allJbTb
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum+2, CCSizeMake(self.tvW, self.thisH-50), callFun, callFun2, self.tvH, self.tvLen)

    if self.tvLen<1 then
        G_addWrapLb(self.bgLayer, ccp(15, self.thisH*0.5), getlocal("aitroops_selectPanel_null_tips"), G_getLS(25,22), self.thisW-30, {anchorCcp=ccp(0,0.5), lbType="center"})
    end
end

function aiTroopsAiTJDialog:tvHandler(cell,idx,cellH)
    local tjCfg=self.allJbTb[idx+1]
    local jbCfg=aiTroopsCfg.teamEffectList[ tjCfg[1] ]
    local qdNum=tjCfg[2]
    local aiVoTb=tjCfg[3]
    local jbInfoTb=aiVoTb[1]:getJBData()
    local jbInfo=nil
    for k,v in pairs(jbInfoTb) do
        if v.tid==tjCfg[1] then
            jbInfo=v
        end
    end

    local bkg=G_addScale9Sp(cell, ccp(10, self.tvH-5), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(self.tvW-20,self.tvH-5), {anchorCcp=ccp(0,1)} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    G_addSp(bkg, ccp(10,bkgH*0.6), jbInfo.icon , {anchorCcp=ccp(0,0.5)})
    G_addWrapLb(bkg, ccp(120, bkgH*0.6), jbInfo.desc2, G_getLS(22,16), 320, {anchorCcp=ccp(0,0.5)})
    G_addWrapLb(bkg, ccp(10, 25), jbInfo.desc3, G_getLS(22,16), bkgW-10, {fColor=jbInfo.color,anchorCcp=ccp(0,0.5)})
    local function autuSet()
        if self.callBack then
            self.callBack(aiVoTb)
            self:close()
        end
    end
    G_addBtn(bkg, self.layerNum, ccp(bkgW-10, bkgH*0.6), getlocal("aiTroops_lb59"), G_UI_Btn5, G_UI_Btn5, autuSet, {anchorCcp=ccp(1,0.6), touchNum=5})
    return cell
end

function aiTroopsAiTJDialog:dispose()
    
end
