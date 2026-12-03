acSjglTab1=commonDialog:new()

function acSjglTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acSjglTab1:init(layerNum,parent)
    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()
    
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.appear = vo.appear

    self:initTableView()
    return self.bgLayer
end

function acSjglTab1:initTableView()
    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()

    local str = "ac_sjgl_banner.png"
    local infoStr = "ac_sjgl_info"
    local banner = G_addSp_noPlist(self.bgLayer, "public/acSjgl/sjglBkg1.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    local lb1,lb2 = G_addAcTime(banner, vo.st, vo.acEt, ccp(G_getW(banner)/2,G_getH(banner)-95), {anchorCcp=ccp(0.5,0.5),type=0,childNum=99})
    lb1:setColor(G_textColor)
    local paramTb ={{},{},{},{acCfg.atime[1],acCfg.atime[2],acCfg.atime[3]},}
    G_addInfoBtn(banner, self.layerNum, ccp(G_getW(banner)-5,G_getH(banner)-95), 4, infoStr, {anchorCcp=ccp(1,0.5),touchNum=9,childNum=99,paramTb=paramTb})

    local function selBuff()
        local function closeCallBack()
            self.parent:updateUI()
        end
        acSjglVoApi:showBuffSD(self.layerNum+1,closeCallBack)
    end
    G_addBtn(banner, self.layerNum, ccp(55,1025), " ", "acSjgl_btn2.png", "acSjgl_btn2.png", selBuff, {anchorCcp=ccp(0.5,0.5)})

    if not vo.speedType or not table.contains(acCfg.speedType,vo.speedType) then
        selBuff()
    end

    self.ani1Pic = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-455), "acSjgl_ani1_9.png", {anchorCcp=ccp(0.5,0.5), childNum=3})

    self:showOther()
end

function acSjglTab1:showOther()
    if self ~= nil and self.rNode ~= nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode = nil
	end

	self.rNode = CCNode:create()
	self.rNode:setPosition(0,0)
	self.bgLayer:addChild(self.rNode)

    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()

    local function selTransItem()
        local function closeCallBack()
            self.parent:updateUI()
        end
        local function playAni(_,data)
            local reward=FormatItem(data)
            local function callFunc1()
                self.ani1Pic:setVisible(false)
            end
            local function callFunc2()
                G_addOneEff(self.bgLayer, ccp(G_SW/2,G_SH-455), 9, "acSjgl_ani1_", {delay = 0.1, anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, startIdx = 0})
                G_addOneEff(self.bgLayer, ccp(G_SW/2,G_SH-455), 9, "acSjgl_ani2_", {delay = 0.1, anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}, startIdx = 0})
            end
            local function callFunc3()
                self.ani1Pic:setVisible(true)
                G_showRewardTip(reward,true)
            end

            local callFunc1=CCCallFunc:create(callFunc1)
            local callFunc2=CCCallFunc:create(callFunc2)
            local delayTime1 = CCDelayTime:create(1)
            local callFunc3=CCCallFunc:create(callFunc3)

            local acArr=CCArray:create()
            acArr:addObject(callFunc1)
            acArr:addObject(callFunc2)
            acArr:addObject(delayTime1)
            acArr:addObject(callFunc3)
                
            local seq=CCSequence:create(acArr)
            self.bgLayer:runAction(seq)
        end
        acSjglVoApi:selItemType1(self.layerNum+1,closeCallBack,playAni)
    end
    local tBtn,_,tBtnLb = G_addBtn(self.rNode, self.layerNum, ccp(G_SW/2,235), getlocal("ac_sjgl_lb1"), "acSjgl_btn1.png", "acSjgl_btn1.png", selTransItem, {anchorCcp=ccp(0.5,0.5)})
    tBtnLb:setColor(G_ColorBlack)

    local leftNum = vo.type1T or 0
    G_addLb(self.rNode, ccp(G_SW/2,290), getlocal("ac_sjgl_lb2",{leftNum,acCfg.rtime}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

end

function acSjglTab1:tick()

end

function acSjglTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self:showOther()
end

function acSjglTab1:dispose()

    G_rj("public/acSjgl/sjglBkg1.jpg")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end