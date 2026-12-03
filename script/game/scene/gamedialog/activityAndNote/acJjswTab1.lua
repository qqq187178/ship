acJjswTab1={}

function acJjswTab1:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.proItem = {}

    self.jjNum=6
	return nc

end	

function acJjswTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acJjswTab1:initView()
    local vo = acJjswVoApi:getAcVo()
    G_addSp_noPlist(self.bgLayer, "public/acJjsw/ac_jjsw_bkg.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1)})

    local function gotoFun()
        G_goToDialog("jj5",self.layerNum,true)
    end
    local topBkg = G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-210), "ac_jjsw_banner1.png", {anchorCcp=ccp(0.5,1)})
    G_addWrapLb(topBkg, ccp(50, G_getH(topBkg)*0.5), getlocal("ac_jjsw_desc1"), 20, 300, {anchorCcp=ccp(0, 0.5),lbType="left"})
    local gotoBtn = G_addBtn(topBkg, self.layerNum, ccp(G_getW(topBkg)-120, G_getH(topBkg)*0.4), getlocal("activity_heartOfIron_goto"), "ac_jjsw_btn_goto.png", "ac_jjsw_btn_goto.png", gotoFun, {touchNum=3,anchorCcp=ccp(0.5,0.5),childNum=1, lbTag=111})
    local gotoLb = tolua.cast(gotoBtn:getChildByTag(111),"CCLabelTTF")
    gotoLb:setPositionY(G_getPy(gotoLb)+5)

    local function selectFun(a,b,tag)
        print(a,b,tag)
        local function selectCallBack(mechaId)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jjsw then
                    acJjswVoApi:updateData(sData.data.jjsw)
                    self:updateUI()
                end
            end
            socketHelper:jjsw_setm(mechaId and tonumber(RemoveFirstChar(mechaId)) or 0, tag, realSwitchSubTab)
        end
        local mid = vo.pos and vo.pos[tag] and "m"..vo.pos[tag] or nil
        mechaVoApi:showFightSelectSD_jjsw(self.layerNum+1, self, mid, selectCallBack)
    end

    self.cardTb = {}
    local cardW=209
    local midW=3
    for i=1,3 do
        local sx=G_getCenterSx(G_SW, cardW, 3, midW)
        local bkgSp = G_addSp(self.bgLayer, ccp(sx + (i-1) * (cardW + midW), G_SH-350-291), "ac_jjsw_m0.png", {anchorCcp=ccp(0.5,0.5), childNum=5})
        local bw = G_getW(bkgSp)
        local bh = G_getH(bkgSp)
        local selectSp = G_addSp(bkgSp, ccp(bw*0.5, bh*0.57), "ac_jjsw_plus.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=selectFun, tag=i})
        local buffNameLb = G_addWrapLb(bkgSp, ccp(bw-15, bh-30), getlocal("ac_jjsw_buff_name_"..i), G_getLS(20,18), bw-30, {anchorCcp=ccp(1, 1),lbType="right"})
        local buffValueLb = G_addLb(bkgSp, ccp(bw-15, G_getPy(buffNameLb)-G_getH(buffNameLb)-10),"", 20, {anchorCcp=ccp(1,0.5)})
        self.cardTb[i] = {selectSp, buffValueLb, bkgSp}
        for i2=1,self.jjNum do
            local bkgSp = G_addSp(self.bgLayer, ccp(sx + (i-1) * (cardW + midW), G_SH-350-291), "ac_jjsw_m"..i2..".png", {anchorCcp=ccp(0.5,0.5), opacity=0, childNum=4})
            table.insert(self.cardTb[i], bkgSp)
        end

        local function buffFun(tag)
            acJjswVoApi:showbuffSD(self.layerNum,self.bgLayer,tag)
        end
        G_addBtn(bkgSp, self.layerNum, ccp(bw*0.5, 60), getlocal("ac_jjsw_btn_lb_buff"), "ac_jjsw_btn.png", "ac_jjsw_btn.png", buffFun, {touchNum=3,anchorCcp=ccp(0.5, 0),childNum=3,tag=i})
    end
end

function acJjswTab1:updateUI()
    local vo = acJjswVoApi:getAcVo()
    local cfg = acJjswVoApi:getAcCfg()
    for i=1,3 do
        local selectSp = self.cardTb[i][1]
        local buffValueLb = self.cardTb[i][2]
        local bkgSp = self.cardTb[i][3]
        local strengthNum = tonumber(vo.posStr and vo.posStr[i] or 0)
        local mid = vo.pos[i]
        if mid and mid~=0 then
            -- bkgSp:initWithSpriteFrameName("ac_jjsw_m"..vo.pos[i]..".png")
            bkgSp:setOpacity(0)
            for i2=1,self.jjNum do
                self.cardTb[i][3+i2]:setOpacity(mid==i2 and 255 or 0)
            end
            selectSp:setVisible(false)
            if i~=2 then
                local buffValue = acJjswVoApi:getBuff(i, strengthNum)
                buffValueLb:setString(getlocal("armorMatrix_suit_add_attr", {buffValue*100}))
                buffValueLb:setColor(G_ColorBlue)
            else
                buffValueLb:setString("")
            end
        else
            bkgSp:setOpacity(255)
            for i2=1,self.jjNum do
                self.cardTb[i][3+i2]:setOpacity(0)
            end
            selectSp:setVisible(true)
            buffValueLb:setString(getlocal("aiTroops_lb82", {strengthNum}))
            buffValueLb:setColor(G_ColorYellowPro)
        end
    end
end


function acJjswTab1:dispose()
    self.proItem = {}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
