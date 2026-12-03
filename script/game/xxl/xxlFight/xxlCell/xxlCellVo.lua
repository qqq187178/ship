xxlCellVo={}

function xxlCellVo:new(parent, id, allTb, px, py)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.str="cell"
    nc.parent=parent
    nc.cellW=XC_cellW
    nc.id=id
    nc.hNum,nc.lNum=XC_getHLById(id)
    nc.bkg=id%2==0 and "xxl_p_fightScene1.png" or "xxl_p_fightScene2.png"
    nc.mTypeTb=xxlCellVoApi:getMonsterType(nc.lNum)

    nc.sx=(nc.lNum-1)*nc.cellW
    nc.sy=(nc.hNum-1)*nc.cellW
    nc.posTb=ccp(nc.sx, nc.sy)

    nc.tSx=px+nc.sx
    nc.tSy=py+nc.sy
    nc.tPosTb=ccp(nc.tSx, nc.tSy)
    local hw=nc.cellW*0.5
    nc.tRect=XXL_getRect(nc.tSx-hw, nc.tSy-hw, nc.cellW, nc.cellW)

    nc.leftCell=xxlCellVoApi:getCellLeft(nc.lNum, id, allTb)
    nc.downCell=xxlCellVoApi:getCellDown(nc.hNum, id, allTb)
    nc.rightCell=nil
    nc.upCell=nil

    nc.type=xxlCellVoApi:getCellType(nc.leftCell, nc.downCell)
    nc.colorType=nc.type
    nc.pic=XC_getCellType(nc.type)
    nc.attNum=xxlSoliderMag:ins():getAttTb()[nc.type] or 0
    

    nc.zType=nil--强制指定类型,用于合成特殊类型,4连消炸弹 5连消核弹
    nc.isXc=false--是否是被消除状态
    nc.isHc=nil--是否是高级合成，是的话不动
    nc.lpType=nil--消除前的类型，用来判断蓝给哪个类型加
    nc.cell=nil
    nc.isPass=false--用于检测消除，是否跳过检测
    return nc
end

function xxlCellVo:getLpAttNum()
    local lpAttNum=xxlSoliderMag:ins():getAttTb()[self.lpType%10] or 0
    return lpAttNum
end

function xxlCellVo:setType(type)
    self.cell:checkSpecialEff()
    self.type=type
    self.colorType=type
    self.attNum=xxlSoliderMag:ins():getAttTb()[self:getType2()] or 0
end

function xxlCellVo:initVo(allTb)
    self.rightCell=xxlCellVoApi:getCellRight(self.lNum, self.id, allTb)
    self.upCell=xxlCellVoApi:getCellUp(self.hNum, self.id, allTb)
end

-- 获取真实类型，比如类型1，101，201，都是类型1
function xxlCellVo:getType2()
    local type=self.type%10
    return type
end
